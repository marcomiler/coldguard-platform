# Guía de exposición: sustentación final de ColdGuard

Presentación: `ColdGuard - Sustentación final.pptx` (13 diapositivas, Capítulos XI a XIV).
Duración objetivo: **8 minutos**. Los tiempos son acumulados para saber si vas adelantado o atrasado.

| N.º | Diapositiva | Tiempo | Acumulado |
|---|---|---|---|
| 1 | Carátula | 0:20 | 0:20 |
| 2 | Índice | 0:15 | 0:35 |
| 3 | Contexto: problema y solución | 0:45 | 1:20 |
| 4 | XI · Priorización y flujo | 0:45 | 2:05 |
| 5 | XI · Evidencias de tickets | 0:50 | 2:55 |
| 6 | XII · Monitoreo y umbrales | 0:40 | 3:35 |
| 7 | XII · Niveles Info, Warning y Error | 0:40 | 4:15 |
| 8 | XIII · DRP | 0:45 | 5:00 |
| 9 | XIII · Alta disponibilidad y backups | 0:40 | 5:40 |
| 10 | Retrospectiva: qué mejoramos | 0:50 | 6:30 |
| 11 | Burndown de los Sprints 7 y 8 | 0:40 | 7:10 |
| 12 | XIV · Conclusiones e impacto | 0:40 | 7:50 |
| 13 | Gracias por su atención | 0:10 | 8:00 |

---

## 1. Carátula (0:20)

> "Buenos días. Presento ColdGuard, un sistema de monitoreo térmico y gestión de incidentes para la cadena de
> frío. En esta entrega muestro cómo el sistema se opera y se mantiene disponible: gestión de incidentes,
> monitoreo, continuidad del servicio y conclusiones."

- Señala con la mirada el panel derecho: son los cuatro resultados que vas a demostrar. No los leas todavía.

## 2. Índice (0:15)

> "Empiezo con un minuto de contexto, luego un capítulo por bloque: incidentes, monitoreo y continuidad.
> Cierro con la retrospectiva, los burndown y las conclusiones."

## 3. Contexto (0:45)

> "FríoAndes Logística guarda vacunas, lácteos, pescado y frutas en cámaras con rangos distintos. Tenía tres
> problemas: detectaba tarde, trataba todas las alarmas igual y no tenía evidencia para una auditoría.
> ColdGuard recibe la lectura del sensor, la compara con el perfil del equipo y, si se desvía, crea el
> incidente, lo prioriza, avisa al responsable y deja todo auditado. Está desplegado en Azure con Terraform."

- Recorre con el puntero el flujo de izquierda a derecha y detente en *Incident*.

## 4. Capítulo XI · Priorización y flujo (0:45)

> "La prioridad nunca se pone a mano. Siguiendo ITIL 4, cruzamos el impacto, que es la criticidad del equipo,
> con la urgencia, que es cuánto se desvía y cuánto persiste. Una cámara de vacunas es crítica: si la
> desviación es inmediata, es P1. Cada prioridad tiene un tiempo para reconocer y otro para resolver; un P1 se
> reconoce en cinco minutos y se resuelve en treinta."

- Cierra con el flujo: "Creado, reconocido, escalado y cerrado. Solo el Técnico cierra, y siempre con causa."

## 5. Capítulo XI · Evidencias de tickets (0:50)

> "Dos incidentes reales de la validación. A la izquierda, la cámara de vacunas subió a 15 grados: el sistema
> abrió un P1, el Supervisor lo reconoció en 14 segundos y el Técnico lo cerró en 2 minutos 55 segundos con
> la causa, una falla del compresor. Las 34 lecturas siguientes se sumaron al mismo incidente, sin duplicarlo.
> A la derecha, un incidente de la plataforma: se cayó el servicio de notificaciones, llegó la alerta y se
> abrió el ticket P2 en GitHub Issues; se resolvió en 1 minuto 36 segundos sin perder ningún aviso."

## 6. Capítulo XII · Monitoreo y umbrales (0:40)

> "Vigilamos las cuatro señales que recomienda la ingeniería de confiabilidad: latencia, tráfico, errores y
> saturación. Los umbrales salen de lo medido: en operación normal el p95 es de 89 milisegundos, así que la
> alerta de latencia está en un segundo. Todo lo que impide crear o notificar un incidente se detecta en uno o
> dos minutos, dentro de los cinco del P1. En la prueba sostenida de 1 368 lecturas por minuto no se disparó
> ninguna alerta."

## 7. Capítulo XII · Niveles Info, Warning y Error (0:40)

> "Cada evento tiene un nivel, y el nivel decide quién se entera. Info solo se registra; Warning se revisa en
> el turno; Error despierta a alguien: correo a operaciones y ticket. En la validación se activaron los tres
> niveles a la vez: la caída se detectó en 5 segundos y el correo llegó en menos de dos minutos, como se ve
> abajo."

## 8. Capítulo XIII · DRP (0:45)

> "El plan de recuperación fija dos objetivos: volver a operar en una hora como máximo y perder como máximo una
> hora de datos en local, o 15 minutos en Azure. Identificamos siete escenarios, desde la caída de un servicio
> hasta perder el entorno completo, y cada uno tiene su estrategia. Probamos el más grave, el E4: borramos la
> base de datos y el servicio volvió a operar en 46 segundos."

## 9. Capítulo XIII · Alta disponibilidad y backups (0:40)

> "La alta disponibilidad se basa en que una pieza caída no arrastre al resto. Terminamos el proceso del
> servicio de incidentes y se reinició solo en 15 segundos. Con el servicio de notificaciones caído, el resto
> siguió funcionando y los avisos esperaron en su cola. Los respaldos son automáticos: cada hora en local y
> administrados en Azure, con siete días de retención. Restaurar el último respaldo tomó 2,8 segundos,
> verificado tabla por tabla."

## 10. Retrospectiva: qué mejoramos (0:50)

> "A la izquierda, los compromisos de la retrospectiva del Sprint 6. Cumplimos dos: reservar el último día para
> validar y hacer la prueba sostenida. La saturación del Gateway la replanteamos con alertas. Y uno no lo
> cumplimos: volví a dejar historias de 8 puntos.
> A la derecha, lo que encontramos en el Sprint 7 y cómo lo corregimos en el Sprint 8: todas las historias
> quedaron en 5 puntos o menos, reescribimos las reglas de alerta que no se disparaban, repetimos la prueba de
> reinicio con una falla real y dejamos escrito en los runbooks cómo se prueba cada mecanismo."

- Remata con la frase de abajo: "La lección fue comprobar que cada prueba mide lo que debe."

## 11. Burndown de los Sprints 7 y 8 (0:40)

> "En el Sprint 7 cerramos los 54 puntos dentro del plazo. Los escalones más altos son justamente las dos
> historias de 8 puntos de las que hablé. En el Sprint 8 los escalones son cortos y regulares porque ninguna
> historia supera 5 puntos. Llevamos 20 de 23 puntos; los 3 que faltan son esta sustentación."

## 12. Capítulo XIV · Conclusiones e impacto (0:40)

> "Para FríoAndes, el cambio es pasar de detectar en una ronda manual a detectar en segundos, de alarmas
> iguales a prioridades P1 a P4, de registros dispersos a una bitácora inalterable y de perder la vigilancia
> ante una falla a recuperarse en menos de un minuto. En síntesis, ColdGuard pasó de funcionar a poder
> operarse."

## 13. Gracias por su atención (0:10)

> "Muchas gracias por su atención. Quedo atento a sus preguntas."

---

## Si te quedas sin tiempo

- Acorta la diapositiva 3 a una frase: "Detectaba tarde, sin prioridad y sin evidencia; ColdGuard lo
  automatiza."
- En la 9, menciona solo las tres cifras (15 s, 0 avisos perdidos, 2,8 s).

## Preguntas probables

| Pregunta | Respuesta corta |
|---|---|
| ¿Por qué no hay alta disponibilidad entre zonas en Azure? | Por costo. La continuidad se apoya en reinicio automático, mensajería durable y restauración probada. Entre zonas se activa por configuración cuando el volumen lo justifique. |
| ¿Cómo evitan incidentes duplicados? | Mientras haya uno abierto para el mismo activo, sensor y anomalía, las lecturas nuevas se suman como ocurrencias. |
| ¿Por qué solo las alertas Error envían correo? | Para no saturar a operaciones. Las Warning se revisan en el turno y escalan a ticket si empeoran. |
| ¿Qué pasa si se cae RabbitMQ? | Los eventos quedan en el Outbox y se publican al volver; los consumidores descartan los duplicados. |
| ¿Qué falta para producción real? | Conectar sensores físicos mediante una pasarela IoT; el resto ya corre en Azure. |
