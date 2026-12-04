# Guion de la sustentación final

Duración objetivo: **12 minutos**, unos 5 de presentación y 7 de demostración, más preguntas. La demo
se hace en **producción (Azure)**. El entorno local queda levantado en paralelo como contingencia y
para mostrar el monitoreo con alertas y la restauración en vivo.

## 1. Preparación

### El día anterior

- [ ] Desplegar Azure con el workflow *Azure dev* (plan → aprobación → apply → despliegue → prueba de
      humo). La prueba de humo debe terminar en verde.
- [ ] Tomar las capturas 54 a 57 de la guía de evidencias.
- [ ] Ensayar el recorrido completo una vez, con cronómetro, y anotar los tiempos reales en la
      sección 5.

### 1 hora antes

- [ ] Entorno local de contingencia: `deploy/scripts/up.sh --with-observability --with-simulator`.
      Verificar Grafana (`:3000`), Prometheus (`:9090`), Mailpit (`:8025`) y el frontend local.
- [ ] En Azure: abrir el frontend y confirmar que el inicio de sesión responde. Si quedaron
      incidentes abiertos de un ensayo, cerrarlos como Técnico.
- [ ] Pestañas abiertas en este orden:
  1. Presentación.
  2. Frontend de Azure con sesión de **supervisor**.
  3. Frontend de Azure en una ventana privada con sesión de **technician**.
  4. Frontend de Azure en otra ventana privada con sesión de **auditor**.
  5. Portal de Azure: grupo de recursos y Log Analytics con la consulta por nivel ya escrita.
  6. GitHub Actions: workflow *Azure demo simulator*, listo para ejecutar *start*.
  7. Grafana local, tablero *ColdGuard - Business*.
  8. Terminal en la raíz del repositorio.
- [ ] Ninguna contraseña visible en pantalla: las sesiones ya iniciadas.

## 2. Presentación (≈ 5 min)

| Diapositiva | Mensaje clave | Tiempo |
|---|---|---|
| Problema | Las fallas de frío se detectan tarde y sin evidencia | 0:30 |
| Solución y arquitectura | Telemetría → incidente priorizado → aviso → evidencia, con microservicios, gRPC, eventos y Azure | 1:00 |
| Gestión de incidentes | Matriz impacto × urgencia, flujo y tiempos objetivo | 0:45 |
| Monitoreo y eventos | 12 reglas con umbrales; Error por correo | 0:45 |
| DRP, alta disponibilidad y respaldos | RTO 1 h y RPO 1 h; recuperación probada en 46 s | 0:45 |
| Resultados | P1 reconocido en 14 s y cerrado en 2 min 55 s; 84 de 85 historias cerradas | 0:45 |

## 3. Demostración en producción (≈ 7 min)

| Min | Acción | Qué decir |
|---|---|---|
| 0:00 | GitHub Actions → *Azure demo simulator* → *start* | "Arranco los sensores simulados en Azure; la línea de tiempo empieza en cero" |
| 0:30 | Portal de Azure: aplicaciones de contenedores en *Running* | "Esto es producción: seis aplicaciones en Container Apps, PostgreSQL administrado y Key Vault" |
| 1:00 | Frontend (supervisor): tablero de incidentes. Mientras tanto, explicar el tablero | "El sistema vigila los sensores de 4 cámaras: vacunas, lácteos, pescado y frutas" |
| ≈ 1:30 | Aparece el **P1** de la cámara de vacunas a 15 °C | "Nadie lo creó a mano. Impacto crítico por urgencia inmediata da P1, con 5 minutos para reconocer" |
| 2:00 | Abrir el detalle: gráfica de temperatura con la franja segura de 2 a 8 °C | "Cada lectura nueva fuera de rango suma una ocurrencia; no se duplica el incidente" |
| 2:30 | **Reconocer** y luego **Escalar** con motivo | "El Supervisor reconoce y escala; el sistema avisa por correo al Técnico" |
| 3:15 | Ventana del technician: **Cerrar** sin causa → rechazo; cerrar con causa y resolución | "Solo el Técnico cierra, y siempre con causa: es la evidencia que exige una auditoría" |
| 4:00 | Ventana del auditor: bitácora filtrada por el incidente | "Creado, reconocido, escalado y cerrado, con actor y hora; nadie puede editarlo" |
| 4:30 | Tablero del supervisor: tiempos medios y cumplimiento por prioridad | "MTTA y MTTR salen solos de las marcas de tiempo" |
| 5:00 | Log Analytics: consulta de eventos por nivel | "En producción, los logs estructurados de cada contenedor llegan a Log Analytics" |
| 5:30 | Local: Grafana y Prometheus con las alertas; mostrar la figura del correo de alerta Error | "Doce reglas con nivel Info, Warning o Error; solo las Error despiertan a alguien" |
| 6:15 | Terminal: `deploy/scripts/restore-test.sh` | "Restauro el último respaldo automático y lo verifico tabla por tabla, en unos 3 segundos" |
| 7:00 | Cierre | "El simulacro de pérdida total de la base de datos volvió a operar en 46 segundos frente a un RTO de una hora" |

Si el P1 tarda, se muestran mientras tanto el portal y Log Analytics, minutos 0:30 y 5:00, y se
vuelve al tablero.

## 4. Plan de contingencia

| Falla durante la demo | Respuesta inmediata |
|---|---|
| El frontend de Azure no carga o el inicio de sesión falla | Pasar al frontend local, que ya tiene sesiones abiertas, y decirlo: "este es el entorno de contingencia del DRP, escenario E7". En local: `deploy/scripts/start-demo-sim.sh` y seguir el mismo guion; el P1 aparece cerca de 0:55 |
| El workflow del simulador no arranca o espera aprobación | Aprobarlo; si no avanza en 1 minuto, usar el simulador local |
| El P1 no aparece en 2 minutos | Mostrar el P1 de un ensayo previo, cerrado, y su bitácora; continuar con el resto |
| Se cae la conexión a Internet | Todo el recorrido funciona en local sin Internet |
| Falla la restauración en vivo | Mostrar las figuras 43 y 45 con los resultados medidos |

## 5. Registro de ensayos

| Ensayo | Fecha | Entorno | Duración | Incidencias | Ajuste |
|---|---|---|---|---|---|
| 1 | | Azure | | | |
| 2 | | Azure | | | |

## 6. Después de la sustentación

- [ ] Detener el simulador en Azure: workflow *Azure demo simulator* → *stop*.
- [ ] Capturar el costo acumulado del mes.
- [ ] `terraform destroy`, con aprobación, siguiendo el runbook "Costos y desmontaje de Azure".
- [ ] Cerrar la HU-085 y el milestone del Sprint 8.
