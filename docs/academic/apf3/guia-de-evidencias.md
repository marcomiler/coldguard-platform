# Guía de evidencias del informe APF3

Documento de trabajo (no forma parte del informe). Continúa la numeración del APF2: la última
figura fue la 21 y la última tabla la 57. Cada captura se guarda en `evidencias/` con el nombre
indicado y se pega en la sección señalada.

## Cómo se inserta una figura (APA 7, igual que en el APF2)

1. Línea con **Figura N** en negrita.
2. Línea siguiente con el título de la figura en *cursiva*.
3. La imagen centrada, con ancho máximo de 16 cm.
4. Debajo, en tamaño normal: *Nota.* Fuente y fecha de la captura.

## Figuras del informe

| Figura | Qué muestra | Sección | Archivo | Quién |
|---|---|---|---|---|
| 22 | Selector de plantillas de solicitud en GitHub | 8.1 | `figura-22-plantillas-solicitud.png` | Claude |
| 23 | Solicitud de servicio registrada y atendida | 8.1 | `figura-23-solicitud-atendida.png` | Claude |
| 24 | Cambio aprobado: ejecución del despliegue con la aprobación del revisor | 8.2 | `figura-24-cambio-aprobado.png` | Claude |
| 25 | Resultado del pipeline de CI en un pull request | 9.1 | `figura-25-ci-exitoso.png` | Claude |
| 26 | El pipeline detiene un cambio defectuoso | 9.1 | `figura-26-ci-fallo-intencional.png` | Claude |
| 27 | Publicación de las seis imágenes con su etiqueta | 9.2 | `figura-27-release-imagenes.png` | Claude |
| 28 | Paquetes de imágenes en el registro de GitHub | 9.2 | `figura-28-paquetes-ghcr.png` | Claude |
| 29 | Resumen del despliegue en Azure (plan y apply) | 9.2 | `figura-29-apply-azure.png` | Claude |
| 30 | Prueba de humo del despliegue: 13 comprobaciones | 9.2 | `figura-30-smoke-azure.png` | Claude |
| 31 | Recursos del grupo `rg-coldguard-dev` en el portal de Azure | 9.2 | `figura-31-recursos-azure.png` | **Tú** |
| 32 | Frontend publicado y funcionando en el navegador | 9.2 | `figura-32-frontend-navegador.png` | **Tú** |
| 33 | Verificación de seguridad del Gateway: 200 con token, 401 sin token, 403 por rol | 9.2 | `figura-33-seguridad-gateway.png` | **Tú** |
| 34 | Resumen de la prueba de carga (k6) | 10.2 | `figura-34-k6-resumen.png` | Claude |
| 35 | Grafana: latencia y errores durante la carga | 10.2 | `figura-35-grafana-latencia.png` | Claude |
| 36 | Grafana: pool de conexiones, Outbox y colas durante la carga | 10.1 | `figura-36-grafana-recursos.png` | Claude |
| 37 | Logs de los contenedores en Log Analytics | 10.2 | `figura-37-log-analytics.png` | **Tú** |
| 38 | Costo acumulado en Azure Cost Management | 10.1 | `figura-38-costo-azure.png` | **Tú** |
| 39 | Burndown chart del Sprint 7 | 10.3 | `figura-39-burndown-sprint7.png` | Claude |
| 40 | Burndown chart del Sprint 8 (en curso) | 10.3 | `figura-40-burndown-sprint8.png` | Claude |

## Capturas que haces tú (antes de destruir el entorno)

Guarda cada una con el nombre indicado en `docs/academic/apf3/evidencias/`. Oculta o recorta el ID
de suscripción y el correo si aparecen.

**Figura 31, recursos de Azure.** Portal de Azure, Grupos de recursos, `rg-coldguard-dev`.
Vista "Overview" con la lista de recursos visible (base de datos, Key Vault, entorno y aplicaciones
de contenedores, cuenta de almacenamiento, Log Analytics). Si la lista es larga, captura dos pantallas.

**Figura 32, frontend en el navegador.** Abre la dirección del sitio (`https://stcgfek6azmp.z9.web.core.windows.net`),
inicia sesión con `supervisor` y captura la lista de incidentes con la barra de direcciones visible.
No captures la contraseña.

**Figura 33, seguridad del Gateway.** En Bruno, una sola imagen con las tres respuestas, por
ejemplo en tres pestañas lado a lado o tres capturas unidas: la lista de activos con token (200), la
misma petición sin token (401) y `GET /api/v1/users` con el usuario `technician` (403).

**Figura 37, Log Analytics.** Portal, espacio de trabajo `log-coldguard-dev`, Logs, ejecuta:

```
ContainerAppConsoleLogs_CL
| where TimeGenerated > ago(3h)
| summarize Registros = count() by ContainerAppName_s
| order by Registros desc
```

Captura la consulta y el resultado.

**Figura 38, costo.** Portal, Cost Management, Cost analysis, ámbito de la suscripción, vista
"Accumulated cost" del mes actual. Si aún no hay datos (puede tardar un día), anótalo y la
reemplazamos por la captura de la alerta de presupuesto.

## Tablas que me da cada evidencia

Las tablas 58 en adelante las redacto yo en los capítulos VIII a X a partir de los documentos del
proyecto; no requieren captura.
