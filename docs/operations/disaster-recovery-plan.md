# Plan de Recuperación ante Desastres (DRP)

## 1. Objetivo y alcance

Restablecer el servicio de ColdGuard tras una falla grave, con una pérdida de datos acotada y en un
tiempo conocido. El plan cubre los dos entornos de la solución:

- **Producción en Azure**: Azure Container Apps (seis aplicaciones), PostgreSQL Flexible Server,
  Key Vault, Log Analytics y el sitio estático del frontend, creados con Terraform.
- **Entorno local** con Docker Compose, que además es el entorno de contingencia de la demostración.

## 2. Objetivos de recuperación

El equipo adopta los siguientes objetivos:

| Objetivo | Valor | Fundamento |
|---|---|---|
| **RTO** (tiempo máximo para volver a operar) | **1 hora** para el servicio completo | Debe ser menor que la ventana en que un producto fuera de rango sin vigilancia se daña; los incidentes P1 piden reconocimiento en 5 minutos y resolución en 30 minutos, y la plataforma no puede estar fuera más que el doble de esa resolución |
| **RPO** (pérdida máxima de datos) | **1 hora** en el entorno local; **15 minutos** en Azure | En local hay un respaldo automático cada hora. En Azure el servidor de base de datos tiene respaldos automáticos con restauración a un punto en el tiempo dentro de los 7 días de retención |
| Retención de respaldos | 7 días | Cubre una semana de operación y deja recuperar un error detectado tarde |

## 3. Componentes críticos

| Componente | Criticidad | Qué se pierde si falla | Cómo se recupera |
|---|---|---|---|
| PostgreSQL (datos de activos, telemetría, incidentes, identidad, auditoría, notificaciones) | Crítica | Todo el estado de negocio y la bitácora | Restauración desde respaldo (local) o restauración a un punto en el tiempo (Azure) |
| Incident Service (incidentes, identidad, auditoría) | Crítica | Apertura y gestión de incidentes, inicio de sesión | Reinicio automático; los eventos pendientes quedan en el Outbox y se publican al volver |
| Telemetry Service | Crítica | Recepción de lecturas | Reinicio automático; el simulador conserva hasta 5 000 lecturas en memoria y las reenvía |
| Gateway | Crítica | Acceso de los usuarios | Reinicio automático; no guarda estado |
| RabbitMQ | Alta | Mensajes en tránsito | Reinicio automático; colas y mensajes durables; el Outbox reenvía lo no confirmado y los consumidores son idempotentes |
| Asset Service, Notification Service | Alta | Catálogo de activos; envío de correos | Reinicio automático; los avisos pendientes esperan en su cola |
| Key Vault (secretos de Azure) | Alta | Arranque de las aplicaciones | Borrado suave de 7 días; Terraform lo vuelve a crear |
| Código, imágenes y configuración | Alta | Capacidad de reconstruir | Están versionados en GitHub y en el registro de imágenes; no dependen del entorno |
| Métricas, logs y trazas | Baja | Historial de diagnóstico | No se respaldan; se regeneran |

## 4. Escenarios y estrategia de recuperación

| # | Escenario | Detección | Estrategia | Tiempo esperado |
|---|---|---|---|---|
| E1 | Un servicio se cae o se bloquea | Alerta Error "Servicio no disponible" (1 min) | El orquestador lo reinicia solo: política de reinicio en Docker y sondas de salud en Container Apps. Si no vuelve, se redespliega la última imagen | Minutos |
| E2 | RabbitMQ se reinicia | Alerta Error "Servicio no disponible" | Reinicio automático; los productores reintentan desde el Outbox y los consumidores descartan duplicados | Minutos |
| E3 | Corrupción o borrado de datos (error humano o de software) | Reporte de usuario, auditoría o fallas de consulta | Restaurar el respaldo anterior al daño; en Azure, restaurar a un punto en el tiempo en un servidor nuevo y apuntar las aplicaciones a él | ≤ 1 hora |
| E4 | Pérdida del servidor de base de datos | Alerta Error en todos los servicios con base de datos | Azure: restaurar el último punto disponible en un servidor nuevo. Local: recrear el volumen y restaurar el último respaldo | ≤ 1 hora |
| E5 | Pérdida del entorno completo (grupo de recursos borrado, región no disponible) | Todas las alertas; el sitio no responde | Volver a crear la infraestructura con Terraform, desplegar las imágenes ya publicadas con el pipeline y restaurar la base de datos | ≤ 1 hora, más la restauración |
| E6 | Exposición de un secreto | Revisión o aviso | Rotar el secreto en Key Vault (o en el archivo de entorno local), reiniciar las aplicaciones y revisar la bitácora | Minutos |
| E7 | Azure no disponible el día de la demostración | El sitio no responde | Activar la contingencia: levantar el entorno local con Docker Compose y su simulador | ≈ 10 minutos con imágenes construidas |

## 5. Procedimiento de recuperación

### 5.1 Activación

1. Quien detecta la falla abre un ticket de incidente de plataforma con prioridad P1 y avisa al
   Administrador de plataforma, que coordina la recuperación.
2. Se identifica el escenario de la tabla 4 y se anota en el ticket la hora de inicio.

### 5.2 Restauración de la base de datos (escenarios E3 y E4)

**Entorno local**

1. Elegir el respaldo: el más reciente anterior al daño, en la carpeta de respaldos automáticos.
2. Detener los servicios que escriben, dejando arriba solo PostgreSQL.
3. Recrear la base de datos y restaurar el respaldo con `pg_restore`.
4. Levantar el resto de servicios y esperar a que todos estén sanos.
5. Verificar: inicio de sesión, lista de incidentes y entrada reciente en la bitácora.

**Azure**

1. Desde el servidor de PostgreSQL, restaurar a un punto en el tiempo anterior al daño. Azure crea un
   servidor nuevo; el original no se toca.
2. Actualizar en Key Vault la cadena de conexión para que apunte al servidor restaurado.
3. Reiniciar las revisiones de las aplicaciones para que tomen el secreto nuevo.
4. Verificar con la prueba de humo del despliegue.

### 5.3 Reconstrucción del entorno (escenario E5)

1. `terraform apply` del entorno sobre una suscripción disponible; requiere aprobación.
2. Ejecutar el pipeline de despliegue con la etiqueta de imagen vigente.
3. Restaurar la base de datos (5.2).
4. Ejecutar la prueba de humo y actualizar la dirección del frontend si cambió.

### 5.4 Cierre

1. Verificar que no quedan alertas Error activas.
2. Anotar en el ticket la hora de fin, el RTO y el RPO reales y la causa raíz.
3. Si hubo pérdida de datos, informar al Supervisor de operaciones qué intervalo se perdió.

## 6. Pruebas del plan

El plan se prueba restaurando un respaldo real y midiendo el tiempo contra el RTO. Se repite la
prueba después de cada cambio en el esquema de la base de datos y, como mínimo, antes de cada
entrega.

Resultado del último simulacro (escenario E4, pérdida de la base de datos, 4 de diciembre de 2026
UTC): servicio completo restablecido en **46 segundos** frente a un RTO de 1 hora, con **13 segundos**
de datos en riesgo frente a un RPO de 1 hora, y sin pérdida de datos respaldados. El detalle está en
el documento de alta disponibilidad y respaldos.

## 7. Roles

| Rol | Responsabilidad |
|---|---|
| Administrador de plataforma | Coordina, ejecuta la restauración o la reconstrucción y cierra el ticket |
| Supervisor de operaciones | Decide la operación manual de las cámaras mientras dura la falla y recibe el informe |
| Técnico de mantenimiento | Revisa físicamente las cámaras afectadas durante la ventana sin vigilancia |
