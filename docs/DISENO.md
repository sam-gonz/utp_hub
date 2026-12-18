# Rediseño de UTP Hub

Se aplicó un estilo minimalista con azul pizarra, superficies opacas y tipografía Open Sans incluida. Las prioridades del inicio son las tareas pendientes, la clase actual y la siguiente. El botón «Apariencia» permite elegir Automático, Claro u Oscuro; la preferencia se guarda.

El inicio muestra las dos entregas más próximas para reservar espacio a las clases; «Ver todas» abre el listado. Las tarjetas muestran el curso, plataforma, urgencia y fecha. Las cuentas se gestionan al final del inicio, con errores y últimas consultas expandibles. El horario indica su procedencia local.

## Capturas

Capturas renderizadas por Flutter a 390 × 844 dp. **Las tareas y el estado de conexión de estas capturas son ilustrativos**, exclusivos del arnés de captura; no se añadieron al contenido de la aplicación ni representan una conexión comprobada con UTP.

| Claro | Oscuro |
| --- | --- |
| ![Inicio claro](diseno-claro.png) | ![Inicio oscuro](diseno-oscuro.png) |

## Validación

- Análisis estático sin problemas.
- 41 pruebas aprobadas: las 32 anteriores y nueve de diseño/horario/tema.
- Se verificaron navegación, pantallas de 360 × 640 dp, texto aumentado a 150%, cambios del sistema, selección persistente, migración de preferencia y cruces de día/semana.
- Contraste calculado de textos y etiquetas principales: al menos 4.5:1 en ambos temas.
- Las capturas se revisaron visualmente con las fuentes y los iconos reales.
- Bundle de Flutter compilado en modo debug; fuentes, iconos y licencias incluidos. Esto no es un APK.
- La ejecución de pruebas usa el motor Flutter con el mismo conjunto de tests, mediante un arnés temporal sin sockets por las restricciones del entorno.

La conexión institucional de Teams/Moodle y la instalación del APK en un dispositivo conservan los límites descritos en [la revisión técnica](REVISION_APP.md).

Consulta la [especificación de colores, jerarquía y comportamiento](../design-system/utp-hub/MASTER.md).
