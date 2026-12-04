# Gestión de incidentes

Proceso operativo con el que ColdGuard detecta, prioriza, atiende y cierra los incidentes, y
herramientas con las que se registra cada ticket. Cubre dos clases de incidente:

| Clase | Qué es | Dónde se registra |
|---|---|---|
| **Incidente de cadena de frío** | Una cámara o equipo fuera de su rango de temperatura, de forma persistente | En ColdGuard: el propio sistema crea el incidente, le asigna prioridad y guarda su ciclo de vida en la bitácora de auditoría |
| **Incidente de plataforma** | Una falla de la solución (servicio caído, errores en el borde, mensajería detenida, pérdida de datos) | En GitHub Issues, con la plantilla "Incidente operativo" y la etiqueta de prioridad |

## 1. Roles

| Rol | Responsabilidad en el proceso |
|---|---|
| Sistema (ColdGuard) | Detecta la anomalía, crea el incidente sin duplicarlo, calcula la prioridad, notifica y audita cada transición |
| Supervisor de operaciones | Reconoce el incidente, coordina la atención y decide el escalamiento |
| Operador | Aplica la contención inicial en la planta y aporta contexto; solo consulta los incidentes |
| Técnico de mantenimiento | Diagnostica e interviene; es el único rol que cierra el incidente, con causa y comentario |
| Auditor | Consulta la bitácora de auditoría, sin permisos de cambio |
| Administrador de plataforma | Atiende los incidentes de plataforma: diagnóstico, recuperación del servicio y cierre del ticket |

## 2. Priorización

La prioridad nunca se asigna a mano: sale de cruzar el **impacto** con la **urgencia**.

- **Impacto** (bajo, medio, alto, crítico): alcance del daño posible. En la cadena de frío lo fija la
  criticidad del activo; por ejemplo, la cámara de vacunas es crítica. En la plataforma, cuántos
  usuarios o procesos quedan sin servicio.
- **Urgencia** (baja, media, alta, inmediata): rapidez de respuesta necesaria. En la cadena de frío
  sale de la magnitud de la desviación y de cuánto tiempo persiste, según el perfil operativo del
  sensor. En la plataforma, del nivel de la alerta: una alerta Error es urgencia alta o inmediata.

| Impacto \ Urgencia | Inmediata | Alta | Media | Baja |
|---|---|---|---|---|
| **Crítico** | P1 | P1 | P2 | P2 |
| **Alto** | P1 | P2 | P2 | P3 |
| **Medio** | P2 | P3 | P3 | P4 |
| **Bajo** | P3 | P4 | P4 | P4 |

Si cambian las condiciones (nuevas lecturas, cambio de criticidad del activo), la prioridad se
recalcula y el cambio queda auditado.

### Tiempos objetivo por prioridad

El equipo adopta los siguientes tiempos; el reloj empieza cuando se crea el incidente.

| Prioridad | Reconocimiento | Resolución | Notificación |
|---|---|---|---|
| P1 | ≤ 5 minutos | ≤ 30 minutos | Correo inmediato al Supervisor |
| P2 | ≤ 15 minutos | ≤ 2 horas | Correo inmediato al Supervisor |
| P3 | ≤ 1 hora | ≤ 8 horas | Correo al Supervisor |
| P4 | Revisión ≤ 1 día hábil | Se programa | Visible en el tablero |

ColdGuard calcula el tiempo medio hasta el reconocimiento (MTTA) y hasta la resolución (MTTR) a partir
de las marcas de tiempo de cada transición, y el Supervisor los consulta en el panel de métricas.

## 3. Flujo de atención

```mermaid
flowchart TD
    A[Lectura fuera de rango<br/>o alerta Error de la plataforma] --> B{¿Hay un incidente abierto<br/>equivalente?}
    B -- Sí --> B1[Se actualiza el incidente existente<br/>sin duplicarlo]
    B -- No --> C[Se crea el incidente<br/>estado CREADO]
    C --> D[Se calcula la prioridad<br/>impacto × urgencia → P1–P4]
    D --> E[Notificación por correo<br/>al Supervisor de operaciones]
    E --> F[Supervisor reconoce<br/>estado RECONOCIDO]
    F --> G[Operador aplica contención<br/>y aporta contexto]
    G --> H{¿Requiere intervención<br/>técnica?}
    H -- Sí --> I[Supervisor escala<br/>estado ESCALADO]
    I --> J[Notificación por correo<br/>al Técnico de mantenimiento]
    J --> K[Técnico diagnostica e interviene]
    H -- No --> K
    K --> L[Técnico cierra con causa<br/>y comentario de resolución<br/>estado CERRADO]
    L --> M[Bitácora de auditoría y<br/>métricas MTTA / MTTR]
    B1 --> M
```

| Paso | Estado | Quién | Qué queda registrado |
|---|---|---|---|
| Detección y registro | CREADO | Sistema | Activo, sensor, tipo de anomalía, impacto, urgencia, prioridad, fecha |
| Notificación | — | Sistema | Entrega del correo por destinatario |
| Reconocimiento | RECONOCIDO | Supervisor de operaciones | Quién y cuándo |
| Escalamiento (opcional) | ESCALADO | Supervisor de operaciones | Motivo, quién y cuándo |
| Cierre | CERRADO | Técnico de mantenimiento | Causa, comentario de resolución, quién y cuándo |

Reglas del flujo:

- Un incidente no se duplica: mientras exista uno abierto para el mismo activo, sensor y tipo de
  anomalía, las nuevas lecturas lo actualizan.
- No se puede cerrar sin causa ni comentario de resolución, y solo lo cierra el Técnico.
- Cada transición se escribe en la bitácora de auditoría con el actor que la hizo; la bitácora no se
  edita.
- La pérdida de señal de un sensor genera un evento de conectividad y una alerta Warning, pero no un
  incidente térmico.

Los incidentes de plataforma siguen el mismo flujo en GitHub Issues: la alerta Error llega por correo,
el Administrador de plataforma abre el ticket con la plantilla "Incidente operativo", lo clasifica con
la misma matriz, aplica el procedimiento de recuperación que corresponde y lo cierra con la causa
raíz y el tiempo de atención.

## 4. Herramientas

| Herramienta | Uso en el proceso |
|---|---|
| ColdGuard (tablero de incidentes) | Registro automático, prioridad, reconocimiento, escalamiento y cierre de los incidentes de cadena de frío; filtros por estado y prioridad |
| Bitácora de auditoría de ColdGuard | Historial inalterable de cada transición, con actor y fecha; la consulta el Auditor |
| Panel de métricas de ColdGuard | MTTA, MTTR e incidentes por prioridad |
| Correo (Mailpit en local) | Avisos de incidente al Supervisor y al Técnico, y alertas Error de la plataforma |
| Prometheus, Alertmanager y Grafana | Detección de fallas de la plataforma con umbrales y niveles Info, Warning y Error |
| GitHub Issues | Tickets de incidentes de plataforma, con plantilla, etiquetas de prioridad y cierre trazable |

## 5. Evidencia de atención de tickets

Validación del 3 de diciembre de 2026 (horas en UTC del 4 de diciembre), con el simulador enviando
telemetría al sistema completo.

### 5.1 Incidente de cadena de frío: cámara de vacunas (P1)

El sensor de la cámara de vacunas pasó a 15 °C, con un rango seguro de 2 a 8 °C. ColdGuard abrió el
incidente sin intervención humana:

| Hora | Transición | Actor | Detalle |
|---|---|---|---|
| 00:35:50 | CREADO | Sistema | Impacto crítico × urgencia inmediata → **P1**; plazos: reconocer antes de 00:40:50 y resolver antes de 01:05:50; correo al Supervisor |
| 00:36:04 | RECONOCIDO | Supervisor de operaciones | — |
| 00:36:04 | ESCALADO | Supervisor de operaciones | Motivo: "Cámara de vacunas a 15 °C; se requiere al técnico en sitio"; correo al Técnico |
| 00:38:45 | CERRADO | Técnico de mantenimiento | Causa: "Falla del compresor de la cámara de vacunas"; resolución: reemplazo del relé del compresor y traslado del lote a la cámara de respaldo |

| Indicador | Objetivo P1 | Resultado |
|---|---|---|
| Tiempo hasta reconocer | ≤ 5 min | 14 s |
| Tiempo hasta resolver | ≤ 30 min | 2 min 55 s |

Mientras el incidente seguía abierto, las nuevas lecturas fuera de rango se registraron como 34
ocurrencias del mismo incidente, sin duplicarlo. Los controles de rol funcionaron:

- El Técnico no pudo reconocer el incidente (respuesta 403).
- El Supervisor no pudo cerrarlo (403).
- Un cierre sin causa ni comentario fue rechazado (400).

Las cuatro transiciones quedaron en la bitácora de auditoría con su actor. El panel de cumplimiento
del período mostró el 100 % de los incidentes reconocidos y cerrados a tiempo.

### 5.2 Incidente de plataforma: Notification Service no disponible (P2)

| Hora | Hecho |
|---|---|
| 00:36:12 | El Notification Service deja de responder |
| 00:36:17 | Prometheus detecta la condición: alerta `ServiceDown`, nivel Error |
| 00:37:58 | Alertmanager envía el correo `[FIRING] ServiceDown (error)` a operaciones |
| 00:38:38 | Se abre el ticket en GitHub Issues con la plantilla "Incidente operativo": impacto medio × urgencia inmediata → **P2** |
| 00:39:20 | Se aplica el procedimiento "Servicio caído" del runbook |
| 00:39:34 | Servicio sano; los 2 avisos retenidos en la cola se entregan y la DLQ queda en 0 |
| 00:43:25 | Alertmanager envía el correo `[RESOLVED]`; se cierra el ticket con la causa raíz y los tiempos |

Tiempo hasta reconocer: 40 s. Tiempo hasta resolver: 1 min 36 s desde la alerta. Ambos dentro de los
objetivos P2, de 15 minutos y 2 horas. Durante la falla no se perdió ningún aviso.
