# Política de detección y manejo de eventos

Define cómo se clasifica cada evento que observa ColdGuard y qué se hace con él. Hay tres niveles, y
el nivel decide quién se entera y en cuánto tiempo.

## 1. Niveles

| Nivel | Criterio | Ejemplos | Manejo |
|---|---|---|---|
| **Info** | Hecho normal de la operación que conviene registrar; no pide acción | Incidente abierto, reconocido o cerrado; calibración vencida; arranque de un servicio | Queda en el log estructurado y como alerta informativa en Prometheus. No notifica |
| **Warning** | Degradación o riesgo que todavía no corta el servicio; se revisa dentro del turno | Latencia p95 del Gateway sobre 1 s; mensajes en una cola de descarte; cola atrasada; pool de conexiones saturado; memoria alta; correo no entregado; sensor sin señal | Alerta visible en Prometheus y Grafana. El Administrador de plataforma la revisa en el turno; si empeora o pasa a Error, se abre un ticket |
| **Error** | Falla que afecta el servicio ahora | Servicio sin responder; más del 5 % de errores en el Gateway; Outbox sin publicar por más de 2 minutos | Alerta que Alertmanager envía por correo a operaciones. Se abre un ticket de incidente de plataforma y se atiende con su prioridad |

Las anomalías de temperatura no pasan por estos niveles. Son incidentes de cadena de frío, y su
prioridad P1–P4 sale de la matriz de impacto por urgencia del proceso de gestión de incidentes.

## 2. Reglas de detección activas

Prometheus evalúa estas reglas cada 15 segundos. La columna "Sostenido" indica cuánto tiempo debe
cumplirse la condición antes de disparar, para no alertar por un pico aislado.

| Alerta | Nivel | Condición | Sostenido |
|---|---|---|---|
| Servicio no disponible | Error | Gateway, Asset, Telemetry, Incident, Notification o RabbitMQ no responden a Prometheus | 1 min |
| Errores en el Gateway | Error | Más del 5 % de las peticiones terminan en 5xx | 5 min |
| Outbox detenido | Error | El evento pendiente más antiguo tiene más de 120 s | 2 min |
| Latencia alta en el Gateway | Warning | p95 de las peticiones de negocio sobre 1 s | 5 min |
| Mensajes en cola de descarte | Warning | Hay al menos un mensaje en una cola de descarte (DLQ) | 1 min |
| Cola atrasada | Warning | Más de 100 mensajes esperando en una cola | 5 min |
| Pool de conexiones saturado | Warning | Hay hilos esperando una conexión a la base de datos | 2 min |
| Memoria JVM alta | Warning | Heap sobre el 85 % | 5 min |
| Fallas de notificación | Warning | Algún correo no se entregó en los últimos 10 min | — |
| Pérdida de conectividad de sensor | Warning | Algún sensor dejó de reportar en los últimos 10 min | — |
| Incidente abierto | Info | Se abrió algún incidente en los últimos 10 min, por prioridad | — |
| Calibración vencida | Info | Venció alguna calibración en la última hora | — |

## 3. Manejo de cada evento

```mermaid
flowchart LR
    S[Métricas y logs<br/>de los servicios] --> P[Prometheus<br/>reglas cada 15 s]
    P -->|Info| I[Registro en<br/>Prometheus y logs]
    P -->|Warning| W[Alerta visible en<br/>Prometheus y Grafana]
    P -->|Error| A[Alertmanager]
    A --> M[Correo a operaciones]
    M --> T[Ticket de incidente<br/>de plataforma]
    W -->|empeora| T
```

1. **Detección**: Prometheus lee las métricas de cada servicio y del broker; los logs estructurados
   llegan a Loki con el identificador de traza, y las trazas a Tempo.
2. **Clasificación**: cada regla lleva su nivel; el criterio de la tabla 1 decide el nivel de una
   regla nueva.
3. **Notificación**: solo las alertas Error salen por correo. Alertmanager las agrupa por nombre y
   nivel, espera 30 s antes del primer aviso, repite cada 4 horas si siguen activas y envía también el
   aviso de resolución.
4. **Atención**: una alerta Error abre un ticket de plataforma. El ticket se clasifica con la matriz
   de impacto por urgencia y se resuelve con el procedimiento de recuperación que corresponde.
5. **Cierre**: el ticket se cierra cuando la alerta pasa a resuelta y el servicio está sano, con la
   causa raíz anotada.

## 4. Diagnóstico de una alerta

| Paso | Herramienta | Qué se busca |
|---|---|---|
| Ver qué está activo | Prometheus, pestaña *Alerts* | Alerta, nivel, desde cuándo |
| Ver la tendencia | Grafana, tableros *Services overview*, *Messaging* y *Business* | Desde cuándo se degradó y qué más cambió |
| Leer los logs | Grafana, explorador de Loki, filtrando por servicio y nivel | Excepciones y el identificador de traza |
| Seguir la petición | Grafana, explorador de Tempo, con el identificador de traza | En qué servicio se cortó la llamada |

## 5. Mantenimiento de la política

Un umbral se revisa cuando dispara sin un problema real (falso positivo) o cuando un problema real no
lo dispara. El cambio de un umbral se tramita como un cambio estándar y se registra en esta política.
