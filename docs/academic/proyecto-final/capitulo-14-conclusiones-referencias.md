# Capítulo XIV: Conclusiones y Referencias

## 14.1 Conclusiones generales e impacto de la solución

### Conclusiones generales

1. **El problema planteado quedó resuelto de punta a punta.** ColdGuard recibe la telemetría de los
   sensores, la compara con el perfil operativo de cada equipo y, ante una desviación, abre un
   incidente sin intervención humana. El incidente se prioriza con la matriz de impacto por urgencia,
   avisa por correo a quien corresponde y guarda cada paso en una bitácora de auditoría. En la
   validación final, un incidente P1 en la cámara de vacunas se reconoció en 14 segundos y se cerró
   en 2 minutos 55 segundos, frente a objetivos de 5 y 30 minutos.

2. **La arquitectura elegida cumplió los atributos de calidad que la justificaban.** Los
   microservicios se comunican por REST solo en el borde, por gRPC con mTLS entre servicios y por
   eventos en RabbitMQ con Transactional Outbox y consumidores idempotentes. En las pruebas, la caída
   de un servicio no afectó a los demás ni perdió mensajes: los avisos retenidos durante la caída del
   Notification Service se entregaron al volver, sin duplicados y con la cola de descarte vacía.

3. **La seguridad se aplicó como control efectivo y no como pantalla.** La autenticación con JWT y
   el control de acceso por rol en el Gateway rechazaron cada acción fuera de rol. El Técnico no pudo
   reconocer un incidente, el Supervisor no pudo cerrarlo y no se aceptó ningún cierre sin causa.
   Toda transición quedó auditada con su actor.

4. **La gestión del servicio se volvió repetible.** El catálogo de solicitudes, la gestión de
   cambios, el pipeline de integración continua y la publicación automática de imágenes permitieron
   desplegar la misma versión en local y en Azure con Terraform. El backlog cerró 84 de 85 historias
   de usuario en ocho sprints; la historia restante es el ensayo de la sustentación.

5. **La operación quedó controlada y medida.** Doce reglas de alerta con umbrales y niveles Info,
   Warning y Error detectaron la caída de un servicio a los 5 segundos y, tras confirmarla durante un
   minuto, avisaron por correo en menos de 2 minutos. El ticket se atendió en 1 minuto 36 segundos
   desde el aviso y se cerró con su causa raíz.

6. **La continuidad del servicio se demostró con pruebas reales.** Los respaldos automáticos se
   generan cada hora con 7 días de retención. Un servicio que se cae se recupera solo en 15 segundos.
   En el simulacro de pérdida total de la base de datos, el servicio volvió a operar en 46 segundos,
   frente a un RTO de 1 hora, sin perder los datos respaldados.

7. **La nube se usó con criterio de costo.** El despliegue en Azure Container Apps, PostgreSQL
   Flexible Server y Key Vault, con los SKU mínimos y un presupuesto con avisos, mostró que la solución
   puede operar en producción a bajo costo. El código no depende del proveedor: el mismo sistema corre
   en local como entorno de contingencia.

### Impacto de la solución para FríoAndes Logística S.A.C.

| Ámbito | Situación sin ColdGuard | Con ColdGuard |
|---|---|---|
| Detección | Una desviación de temperatura se descubre en una ronda manual o cuando el producto ya está dañado | Se detecta en segundos y abre un incidente automáticamente |
| Respuesta | Depende de que alguien vea la alarma local y sepa a quién llamar | El responsable recibe el aviso con la prioridad y el plazo; si hace falta, se escala al técnico |
| Priorización | Todas las alarmas parecen iguales | La prioridad P1–P4 considera la criticidad del equipo y la urgencia de la desviación; una cámara de vacunas no espera como un almacén de frutas |
| Evidencia | Registros dispersos o en papel, difíciles de presentar ante una auditoría sanitaria o un cliente | Bitácora inalterable con quién hizo qué y cuándo, más los tiempos de reconocimiento y resolución por prioridad |
| Mejora continua | No hay datos para saber si la respuesta mejora | MTTA, MTTR y cumplimiento de plazos por período |
| Continuidad | Si falla el sistema, se pierde la vigilancia | Recuperación probada en menos de un minuto y respaldos cada hora |

El impacto esperado es **reducir la pérdida de producto sensible y el riesgo regulatorio** gracias a
una respuesta más rápida y trazable. La reducción efectiva de pérdidas se medirá con los datos de
operación real, comparando el MTTA y el MTTR con el período anterior a la implementación.

### Limitaciones y trabajo futuro

- La telemetría proviene de un simulador. El siguiente paso es conectar sensores reales mediante una
  pasarela IoT.
- En Azure cada servicio tiene una réplica y PostgreSQL no tiene alta disponibilidad entre zonas, por
  costo. La configuración para varias réplicas y la alta disponibilidad de la base de datos ya está
  identificada.
- Los avisos usan correo. Para producción se diseñó la integración con Azure Communication Services,
  y se pueden sumar canales como SMS o mensajería instantánea.
- Las trazas en Azure están desactivadas para no generar costo de ingesta. Su exportación a
  Application Insights se activa por configuración.

## 14.2 Bibliografía

AXELOS. (2019). *ITIL Foundation: ITIL 4 edition*. TSO.

Beyer, B., Jones, C., Petoff, J., & Murphy, N. R. (Eds.). (2016). *Site reliability engineering: How
Google runs production systems*. O'Reilly Media.

Evans, E. (2003). *Domain-driven design: Tackling complexity in the heart of software*.
Addison-Wesley.

Humble, J., & Farley, D. (2010). *Continuous delivery: Reliable software releases through build,
test, and deployment automation*. Addison-Wesley.

International Organization for Standardization. (2018). *Information technology — Service
management — Part 1: Service management system requirements* (ISO/IEC 20000-1:2018).

International Organization for Standardization. (2019). *Security and resilience — Business
continuity management systems — Requirements* (ISO 22301:2019).

Kim, G., Humble, J., Debois, P., Willis, J., & Forsgren, N. (2021). *The DevOps handbook: How to
create world-class agility, reliability, & security in technology organizations* (2nd ed.). IT
Revolution Press.

Kleppmann, M. (2017). *Designing data-intensive applications*. O'Reilly Media.

Microsoft. (2024). *Azure Container Apps documentation*. Microsoft Learn.
https://learn.microsoft.com/azure/container-apps/

Microsoft. (2024). *Backup and restore in Azure Database for PostgreSQL – Flexible Server*.
Microsoft Learn. https://learn.microsoft.com/azure/postgresql/flexible-server/concepts-backup-restore

Newman, S. (2021). *Building microservices: Designing fine-grained systems* (2nd ed.). O'Reilly
Media.

OpenTelemetry Authors. (2024). *OpenTelemetry documentation*. https://opentelemetry.io/docs/

Prometheus Authors. (2024). *Alerting rules*. Prometheus documentation.
https://prometheus.io/docs/prometheus/latest/configuration/alerting_rules/

Richardson, C. (2018). *Microservices patterns: With examples in Java*. Manning Publications.

Schwaber, K., & Sutherland, J. (2020). *The Scrum guide*. https://scrumguides.org/

Swanson, M., Bowen, P., Phillips, A. W., Gallup, D., & Lynes, D. (2010). *Contingency planning guide
for federal information systems* (NIST Special Publication 800-34 Rev. 1). National Institute of
Standards and Technology. https://doi.org/10.6028/NIST.SP.800-34r1

VMware. (2024). *Reliability guide*. RabbitMQ documentation.
https://www.rabbitmq.com/docs/reliability

World Health Organization. (2011). Model guidance for the storage and transport of time- and
temperature-sensitive pharmaceutical products. En *WHO Expert Committee on Specifications for
Pharmaceutical Preparations: Forty-fifth report* (WHO Technical Report Series, No. 961, Annex 9).
World Health Organization.
