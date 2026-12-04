# Guía de evidencias del informe final

Documento de trabajo; no forma parte del informe. Continúa la numeración del APF3, cuya última figura
fue la 32 (la 31 es Log Analytics y la 32 la distribución de latencia). Las tablas nuevas van de la 77 a
la 113. Las figuras se insertan igual que en el APF2 y el APF3 (APA 7): **Figura N** en negrita, el
título en cursiva en la línea siguiente, la imagen centrada con un ancho máximo de 16 cm y debajo
*Nota.* con la fuente y la fecha.

Todas las capturas generadas son del 3 de diciembre de 2026 (horas UTC del 4 de diciembre), sobre el
sistema completo con el simulador enviando telemetría. Los correos personales aparecen difuminados.

## Fuente del texto por sección

| Sección | Documento fuente (se traslada al informe) |
|---|---|
| 11.1 Proceso y diseño de gestión de incidentes | Gestión de incidentes, secciones 1 a 4 |
| 11.2 Evidencias de atención de tickets y herramientas | Gestión de incidentes, secciones 4 y 5 |
| 12.1 Estrategias de monitoreo y umbrales | Estrategia de monitoreo y umbrales |
| 12.2 Políticas de detección y manejo de eventos | Política de detección y manejo de eventos |
| 13.1 Plan de Recuperación ante Desastres | Plan de Recuperación ante Desastres (DRP) |
| 13.2 Alta disponibilidad y backups automatizados | Alta disponibilidad y respaldos automatizados |
| 14.1 y 14.2 | Capítulo XIV: Conclusiones y Referencias |

## Figuras

| Figura | Título | Sección | Archivo | Quién |
|---|---|---|---|---|
| 33 | Flujo del proceso de gestión de incidentes | 11.1 | `figura-33-flujo-incidentes.png` | Listo |
| 34 | Tablero de incidentes con prioridad, plazos y cumplimiento | 11.2 | `figura-34-tablero-incidentes.png` | Listo |
| 35 | Incidente P1 cerrado con causa y resolución | 11.2 | `figura-35-incidente-p1-cerrado.png` | Listo |
| 36 | Ticket de incidente de plataforma atendido de inicio a cierre en GitHub Issues | 11.2 | `figura-36-ticket-plataforma.png` | Listo |
| 37 | Tablero de servicios en Grafana: tasa, errores y latencia | 12.1 | `figura-37-grafana-servicios.png` | Listo |
| 38 | Tablero de negocio en Grafana: incidentes y telemetría | 12.1 | `figura-38-grafana-negocio.png` | Listo |
| 39 | Flujo de detección y manejo de eventos por nivel | 12.2 | `figura-39-flujo-eventos.png` | Listo |
| 40 | Reglas de alerta con alertas Error, Warning e Info activas | 12.2 | `figura-40-alertas-prometheus.png` | Listo |
| 41 | Correo de alerta Error enviado a operaciones | 12.2 | `figura-41-correo-alerta-error.png` | Listo |
| 42 | Correo de resolución de la alerta | 12.2 | `figura-42-correo-alerta-resuelta.png` | Listo |
| 43 | Simulacro de desastre: pérdida de la base de datos y recuperación en 46 segundos | 13.1 | `figura-43-simulacro-desastre.png` | Listo |
| 44 | Respaldos automáticos de la base de datos | 13.2 | `figura-44-respaldos-automaticos.png` | Listo |
| 45 | Simulacro de restauración verificado tabla por tabla | 13.2 | `figura-45-simulacro-restauracion.png` | Listo |
| 46 | Burndown chart del Sprint 7 | 13.3 | `figura-46-burndown-sprint7.png` | Listo |
| 47 | Burndown chart del Sprint 8 | 13.3 | `figura-47-burndown-sprint8.png` | Listo |

Notas sugeridas:

- Figura 40: "Prometheus evalúa doce reglas; al momento de la captura había una alerta Error, una
  Warning y dos Info activas."
- Figura 42: "El aviso incluye también la resolución de la prueba de reinicio del Incident Service."

## Capturas opcionales que haces tú en Azure (después del despliegue)

No están en el informe. Si las tomas, guárdalas en esta carpeta con el nombre indicado y se insertan
en el punto señalado, renumerando las figuras siguientes. Oculta el ID de suscripción y el correo.

**`azure-respaldos.png`, después de la Figura 44 (13.2).** Portal, servidor PostgreSQL, *Backup and restore*. Debe verse la
retención de 7 días y el punto de restauración más antiguo disponible.

**`azure-container-apps.png`, en 13.2 junto a la Tabla 102.** Portal, grupo de recursos, filtrar por *Container App*: las seis
aplicaciones en estado *Running*. Si se puede, abre una aplicación, *Revisions and replicas*, con la
réplica en ejecución.

**`azure-log-analytics-niveles.png`, en 12.2 después de la Figura 40.** Espacio de trabajo de Log Analytics, *Logs*, ejecutar:

```
ContainerAppConsoleLogs_CL
| where TimeGenerated > ago(1h)
| extend nivel = tostring(parse_json(Log_s).level)
| where isnotempty(nivel)
| summarize Eventos = count() by ContainerAppName_s, nivel
| order by ContainerAppName_s asc, nivel asc
```

Captura la consulta y el resultado.

**`azure-produccion.png`, solo para la sustentación.** El frontend publicado con la sesión del `supervisor` y la lista de
incidentes, con la barra de direcciones visible.
