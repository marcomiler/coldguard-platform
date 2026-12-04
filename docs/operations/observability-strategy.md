# Estrategia de monitoreo y umbrales

## 1. Propósito

Detectar a tiempo que ColdGuard dejó de cumplir su función (registrar la telemetría, abrir y notificar
incidentes) y tener la información para diagnosticar por qué. El monitoreo existe para actuar: cada
señal tiene un uso operativo y cada umbral, un nivel y una respuesta definidos en la política de
detección y manejo de eventos.

## 2. Principios

1. **Instrumentación neutral.** Los servicios se instrumentan con OpenTelemetry y Micrometer; el
   destino (stack local o Azure) se elige por configuración, sin tocar el código de negocio.
2. **Señales correlacionadas.** Logs, trazas y eventos de negocio comparten el identificador de traza
   y el de correlación, de modo que una alerta lleva a los logs y a la traza de la misma operación.
3. **Sin datos sensibles.** Nunca se registran tokens, credenciales, cadenas de conexión ni payloads
   completos de telemetría.
4. **Umbrales sostenidos.** Una alerta se dispara solo si la condición se mantiene durante un tiempo
   mínimo, para no reaccionar a picos aislados.
5. **Cardinalidad acotada.** Las métricas no llevan identificadores de incidentes, sensores ni
   usuarios como etiqueta; esos datos van en los logs.

## 3. Qué se monitorea

| Capa | Señal | Cómo se obtiene |
|---|---|---|
| Disponibilidad | Cada servicio responde; salud de base de datos y broker | Prometheus consulta cada servicio cada 15 s; sondas de *liveness* y *readiness* |
| Borde (Gateway) | Peticiones por segundo, porcentaje de errores 5xx, latencia p50/p95/p99 | Histograma de peticiones HTTP |
| Llamadas internas | Latencia y códigos de estado gRPC | Histograma de cliente y servidor gRPC |
| Mensajería | Profundidad de cada cola y de cada cola de descarte, consumidores, eventos del Outbox pendientes y su antigüedad | Métricas del broker y del Outbox |
| Recursos | Conexiones a la base de datos (activas y en espera), memoria y CPU de la JVM, hilos | Métricas de la JVM y del pool de conexiones |
| Negocio | Lecturas recibidas, aceptadas y rechazadas; incidentes abiertos, reconocidos, escalados y cerrados por prioridad; correos enviados y fallidos; pérdidas de conectividad; calibraciones vencidas | Contadores propios de cada servicio |
| Logs | Una línea JSON por evento, con nivel, servicio, identificador de traza y de correlación | Salida estándar de cada contenedor |
| Trazas | Recorrido completo de una operación: Gateway → servicio → base de datos y broker → consumidor | OpenTelemetry |

## 4. Umbrales

El equipo adopta los siguientes umbrales. Se eligieron a partir del comportamiento del
sistema en operación normal, medido en Prometheus, y del tiempo objetivo para reconocer un incidente
P1, que es de 5 minutos: toda falla que impida abrir o notificar un incidente debe detectarse con
holgura dentro de ese plazo.

| Métrica | Umbral | Sostenido | Nivel | Por qué ese valor |
|---|---|---|---|---|
| Servicio sin responder | 1 servicio caído | 1 min | Error | Sin un servicio se corta la cadena lectura → incidente → aviso; 1 min deja margen dentro de los 5 min del P1 |
| Errores 5xx en el Gateway | > 5 % de las peticiones | 5 min | Error | Por encima de 1 de cada 20 peticiones, los usuarios no pueden operar |
| Antigüedad del Outbox | > 120 s | 2 min | Error | El relevo publica cada 0,5 s y la antigüedad máxima medida fue 0,09 s; 2 min sin publicar significa que los incidentes no llegan a notificarse |
| Latencia p95 del Gateway | > 1 s | 5 min | Warning | En operación normal se midió p95 = 89 ms y p99 = 329 ms; 1 s es más de diez veces lo normal |
| Mensajes en cola de descarte | ≥ 1 | 1 min | Warning | Un mensaje agotó sus reintentos y requiere revisión manual |
| Mensajes esperando en una cola | > 100 | 5 min | Warning | Los consumidores no dan abasto |
| Hilos esperando conexión a la base de datos | > 0 | 2 min | Warning | El pool de 10 conexiones por servicio está agotado |
| Memoria heap de la JVM | > 85 % | 5 min | Warning | Antecede a pausas largas o a falta de memoria |
| Correos no entregados | ≥ 1 en 10 min | — | Warning | Un responsable puede no haberse enterado de un incidente |
| Sensor sin señal | ≥ 1 en 10 min | — | Warning | Se pierde visibilidad de una cámara |
| Incidente abierto | ≥ 1 en 10 min | — | Info | Registro de actividad de negocio |
| Calibración vencida | ≥ 1 en 1 h | — | Info | El sensor sigue midiendo, pero debe recalibrarse |

Las alertas Error se envían por correo a operaciones; las Warning y las Info quedan visibles en
Prometheus y Grafana. El detalle del manejo de cada nivel está en la política de detección y manejo
de eventos.

## 5. Herramientas por entorno

| Entorno | Métricas y alertas | Logs | Trazas | Visualización |
|---|---|---|---|---|
| Local (Docker Compose) | Prometheus con las reglas de alerta; Alertmanager envía las alertas Error por correo (Mailpit) | Loki, alimentado por Alloy desde los contenedores | Tempo, a través del OpenTelemetry Collector | Grafana: tableros *Services overview*, *Messaging* y *Business*, con salto de un log a su traza |
| Azure (producción) | Métricas de plataforma de Azure Container Apps (réplicas, reinicios, CPU, memoria) | Log Analytics: los logs JSON de cada contenedor se consultan con KQL | Desactivadas para no generar costo de ingesta; el diseño prevé exportarlas a Application Insights por OTLP | Portal de Azure y consultas de Log Analytics |

En Azure el código no cambia: los mismos logs estructurados llegan a Log Analytics, y la exportación de
trazas a Application Insights se activa por configuración cuando el presupuesto lo permita.

## 6. Campos de correlación

| Permitidos | Prohibidos |
|---|---|
| Identificador de traza y de span | Tokens JWT |
| Identificador de correlación | Credenciales y contraseñas |
| Identificador de incidente, sensor o activo, cuando la operación lo tiene | Cadenas de conexión y claves |
| Nombre del evento de negocio y prioridad | Payloads completos de telemetría |

## 7. Eventos de negocio registrados

Cada transición relevante escribe una línea estructurada **después de confirmarse en la base de
datos**, para que un cambio revertido no deje rastro: incidente creado, reconocido, escalado y
cerrado; pérdida de conectividad de un sensor. La línea incluye el nombre del evento, la fecha, los
identificadores de traza y correlación y la prioridad, nunca datos sensibles.
