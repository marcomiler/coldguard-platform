# Alta disponibilidad y respaldos automatizados

Cómo resiste ColdGuard la caída de una pieza, cómo se respaldan sus datos sin intervención manual y
qué resultados dieron las pruebas.

## 1. Mecanismos de alta disponibilidad

| Mecanismo | Qué resuelve | Local (Docker Compose) | Producción (Azure) |
|---|---|---|---|
| Reinicio automático | Caída o bloqueo de un proceso | Política `unless-stopped` en los servicios y sondas de salud | Container Apps reinicia la réplica cuando falla su sonda |
| Sondas de salud | Saber si un servicio puede atender | *Liveness* y *readiness* en cada servicio; *readiness* solo revisa sus dependencias propias (base de datos y broker) | Las mismas sondas, configuradas en cada aplicación |
| Mensajería durable | Que un servicio caído no pierda trabajo | Colas durables en RabbitMQ; el consumidor confirma después de guardar | Igual, con RabbitMQ en su propia aplicación |
| Transactional Outbox | Publicar eventos aunque el broker no esté | Cada evento se guarda en la misma transacción que el cambio y un relevo lo publica al volver el broker | Igual |
| Consumidores idempotentes | Que un mensaje repetido no duplique efectos | Tabla de mensajes procesados por servicio | Igual |
| Reintentos con espera | Fallas pasajeras | 3 reintentos con espera creciente; luego, cola de descarte (DLQ) | Igual |
| Aislamiento de fallas | Que una caída no arrastre al resto | Cada servicio tiene su esquema y su proceso; si cae Incident Service, activos y sensores siguen operando | Igual |
| Buffer del simulador | Que no se pierdan lecturas si Telemetry cae | Hasta 5 000 lecturas en memoria, reenviadas al volver | Igual |

### Puntos únicos de falla y mitigación

| Punto único | Efecto | Mitigación actual | Evolución prevista |
|---|---|---|---|
| PostgreSQL (una instancia) | Sin base de datos no se registran lecturas ni incidentes | Respaldos automáticos, restauración probada (sección 3) y, en Azure, restauración a un punto en el tiempo | Servidor con alta disponibilidad entre zonas (réplica en espera con conmutación automática) |
| RabbitMQ (un nodo) | Los eventos se acumulan en el Outbox hasta que vuelve | Reinicio automático; el Outbox reenvía sin perder eventos | Clúster de 3 nodos con colas *quorum*, o un broker administrado |
| Una réplica por servicio en Azure | Una caída corta el servicio hasta el reinicio, de segundos | Reinicio automático de Container Apps | Mínimo 2 réplicas por aplicación; los servicios no guardan estado en memoria, así que escalan sin cambios |
| Una sola región | Una caída regional detiene todo | Plan de Recuperación ante Desastres: reconstrucción con Terraform y restauración | Respaldo con redundancia geográfica y despliegue en una región secundaria |

El equipo eligió **una réplica por servicio y PostgreSQL sin alta disponibilidad entre
zonas** para mantener el costo mínimo. La alta disponibilidad se apoya en el reinicio automático, la
mensajería durable y la recuperación rápida desde respaldos. La configuración de varias réplicas
queda lista como un parámetro de Terraform (réplicas mínimas y máximas por aplicación).

## 2. Respaldos automatizados

| Aspecto | Local | Azure |
|---|---|---|
| Qué | Base de datos completa: los seis esquemas y su historial de migraciones | Servidor PostgreSQL completo |
| Cómo | Contenedor dedicado que ejecuta `pg_dump` en formato comprimido | Respaldos automáticos del servicio administrado |
| Frecuencia | Uno al arrancar y luego **cada hora** | Automática y gestionada por Azure: instantáneas del servidor y copia del registro de transacciones, que permite restaurar a un punto en el tiempo |
| Retención | **7 días**; los más antiguos se borran solos | **7 días** |
| Ubicación | Carpeta de respaldos del entorno local, fuera del volumen de la base de datos | Almacenamiento de respaldos de Azure, en la misma región |
| Integridad | Se escribe a un archivo temporal y se renombra solo si `pg_dump` terminó bien; cada ejecución queda registrada con su tamaño | Administrada por Azure |
| Restauración | `pg_restore` sobre una base nueva | Restauración a un punto en el tiempo en un servidor nuevo |

Los mensajes en tránsito de RabbitMQ no se respaldan. Tras una restauración, el Outbox publica lo
pendiente y los consumidores descartan los duplicados. Métricas, logs y trazas son datos de
diagnóstico y tampoco se respaldan.

## 3. Pruebas y resultados

Pruebas ejecutadas el 3 de diciembre de 2026 (UTC 4 de diciembre) sobre el entorno local, con el
simulador generando telemetría.

### 3.1 Respaldo automático

El contenedor de respaldos generó los respaldos sin intervención: al arrancar (00:29:53 UTC, 380 KB)
y en los ciclos siguientes, con el registro `backup ok coldguard-<fecha>.dump <bytes>` en su salida.

### 3.2 Reinicio automático ante la caída de un servicio

| Paso | Hora (UTC) |
|---|---|
| Se termina el proceso de Incident Service dentro de su contenedor | 00:42:54 |
| Docker lo reinicia sin intervención (contador de reinicios: 1) | 00:42:56 |
| El servicio vuelve a estar sano (*readiness*) | 00:43:09 |

**Recuperación sin intervención en 15 segundos.**

### 3.3 Caída de un servicio sin pérdida de mensajes

Con Notification Service detenido, el sistema siguió creando y escalando incidentes. Los 2 avisos
generados quedaron en su cola. Al volver el servicio, 14 segundos después de arrancarlo, la cola se
vació, la DLQ quedó en 0 y los 2 correos se entregaron. El caso quedó registrado en el ticket de
incidente de plataforma.

### 3.4 Simulacro de restauración (sin tocar la base viva)

Restauración del último respaldo automático en una base aparte y comparación tabla por tabla con la
base en uso:

| Resultado | Valor |
|---|---|
| Tablas restauradas | 36 de 36 |
| Filas restauradas | 7 869 |
| Tiempo de restauración | 2,8 s |
| Tiempo total con verificación | 3,2 s |
| Verificación | Correcta: ninguna tabla con más filas que la base viva; las diferencias son datos escritos después del respaldo |

### 3.5 Simulacro de desastre: pérdida de la base de datos

Se eliminó la base de datos de producción local y se recuperó siguiendo el procedimiento del Plan de
Recuperación ante Desastres:

| Paso | Hora (UTC) |
|---|---|
| Último respaldo automático | 00:47:26 |
| Desastre: se detienen los servicios y se elimina la base | 00:47:39 |
| Base recreada y respaldo restaurado | 00:47:54 |
| Todos los servicios sanos, simulador enviando de nuevo | 00:48:25 |

| Indicador | Objetivo | Resultado |
|---|---|---|
| RTO (tiempo hasta volver a operar) | ≤ 1 hora | **46 segundos** |
| RPO (datos en riesgo) | ≤ 1 hora | 13 segundos en esta prueba; como máximo, 1 hora con respaldos cada hora |
| Integridad | Sin pérdida de datos respaldados | Inicio de sesión correcto; los 7 incidentes y la bitácora completa del incidente P1 (creado, reconocido, escalado, cerrado) intactos |
