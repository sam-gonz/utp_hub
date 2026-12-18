# Revisión de UTP Hub — 5 de octubre de 2026

Revisión del código Flutter/Dart, capas de datos y controladores, pantallas y herramientas, configuración Android, widget, notificaciones, sincronización y pruebas. Se conservaron los cambios locales que ya existían. No se publicaron cambios ni se modificaron las cuentas institucionales.

## Hallazgos y correcciones

| Prioridad | Hallazgo | Corrección |
| --- | --- | --- |
| Alta | Teams no tenía autenticación ni consulta Graph; devolvía tareas y avisos constantes | Inicio de sesión Microsoft por código de dispositivo, directorio configurable, renovación de sesión y consultas Graph v1.0 |
| Alta | Credencial Moodle incrustada y compartida por defecto | Eliminada del código; validación de clave introducida en la app y almacenamiento cifrado Android |
| Alta | Fallos de red, tokens y permisos se ocultaban | Estado visible por plataforma, mensajes de 401, 403, 429 y errores Moodle, fecha de última consulta exitosa |
| Alta | Listas vacías no reemplazaban la caché; se reintroducían datos de ejemplo | Caché vacía persistente y formato v2 que no reutiliza la antigua mezcla de tareas reales y constantes |
| Alta | La falla de Moodle podía borrar o mezclar incorrectamente datos de Teams | Actualización independiente por plataforma; conserva caché solo para fuentes fallidas |
| Alta | Riesgo de colisión entre IDs de Moodle y Teams | IDs con plataforma y clase; estados locales independientes |
| Alta | Teams accedía a anuncios `[0]` y `[1]` sin comprobar la lista | Equipos y filtros derivados de los anuncios disponibles; pantalla vacía segura |
| Media | Actualización manual lenta y sincronización de dos horas | Consulta al iniciar y reanudar, cada minuto en primer plano y trabajo periódico Android de 15 minutos |
| Media | Dos refrescos podían informar finalización mientras uno seguía trabajando | Las llamadas concurrentes comparten el mismo Future |
| Media | Horario de hoy fijado a miércoles; domingo mostraba lunes | Día actual y clase en curso calculados con el horario local |
| Media | Widget podía fallar en días sin clase o leer datos de otro isolate sin recargar | Recarga de preferencias/caché, estado sin clases y límites de plataforma Android |
| Media | Alertas urgentes notificaban tareas ya vencidas | Solo tareas aún vigentes; ID numérico estable y distinto por tipo de alerta |
| Media | La primera conexión podía notificar todas las tareas antiguas como nuevas | Primera consulta establece una base de tareas conocidas por plataforma |
| Media | Marcar una tarea entregada podía producir una animación engañosa | El estado remoto entregado tiene prioridad; cancela avisos al observar entregas remotas |
| Media | PDF y simulador podían actualizar un widget ya cerrado | Comprobación de `mounted` y cierre del documento cargado después de salir |
| Media | Deshacer quitaba solo el separador del último trazo | Elimina el trazo completo |
| Media | Exportación ICS sin DTSTART/DTEND, solo miércoles y sin forma de sacar el archivo | Horario completo, horas UTC de Panamá, escape de campos, CRLF, plegado y exportación Android con permiso temporal de lectura |
| Media | Materiales mostraba una ruta Linux y documentos inexistentes como descargas del móvil | Estado vacío veraz y acceso a las plataformas; sin documentos de ejemplo presentados como descargados |
| Media | Datos locales de Kardex parecían consultados al servidor | Etiqueta visible de datos locales sin conexión SIU; documentación de límites |
| Media | Prueba Moodle usaba internet, credencial real y títulos específicos de tareas | Pruebas con HTTP simulado, sin credenciales institucionales ni dependencia de tareas de tu cuenta |
| Media | Mezclar modelos cargados de caché y entidades podía lanzar un error de tipo al sincronizar | Colecciones tipadas explícitamente como entidades y prueba de regresión |

## Validación

- Análisis estático de Flutter/Dart: **sin problemas**.
- Suite unitaria y de widgets: **41 pruebas aprobadas, 0 fallidas**. Incluye caché vacía, respuesta parcial, errores Moodle, paginación Graph, bloqueo de enlaces externos, entregas propias, renovación de tokens, autorización y cancelación Microsoft, calendario y navegación en pantallas compactas. Se añadieron nueve pruebas de horario, tema y rediseño del inicio.
- [Registro de la suite ejecutada](validation-tests.log).
- Código nativo de cifrado y proveedor de calendario compilado con Kotlin 2.4, Java 17 y Android SDK 36, usando las dependencias locales.
- El ejecutor habitual `flutter test` no pudo abrir un socket localhost en este entorno. La suite se ejecutó con el motor `flutter_tester` y un arnés temporal que usa los mismos tests sin un servidor local.
- La compilación de APK se intentó y Gradle falló antes de compilar por la restricción del entorno: `Could not determine a usable wildcard IP for this machine`. No se generó ni instaló un APK actualizado.

## Verificación pendiente fuera de este entorno

La conexión real con UTP sigue pendiente: no hay client ID de Microsoft Entra en el proyecto, no se dispone de sesión institucional autorizada y la red del entorno no permite consultar las cuentas desde la terminal. La implementación está verificada con respuestas simuladas; eso no demuestra que UTP haya autorizado sus servicios.

Sigue [las instrucciones de conexión](CONEXIONES.md). Después, en Android, comprueba inicio de sesión/MFA, permisos institucionales, tareas de una clase real, entregas grupales Moodle, notificaciones con permisos concedidos, ejecución WorkManager y apertura del calendario compartido. El cifrado nativo compilado todavía necesita esa prueba en dispositivo.

Para instalar esta revisión en tu teléfono hace falta compilar el proyecto fuera de la restricción actual. La configuración de release existente usa firma de debug; para distribución oficial se necesita una clave de firma propia. No se sustituyó una clave de firma ni se creó una identidad de publicación.

El horario, las calificaciones, el perfil y el saldo siguen siendo configuración local; no hay API SIU disponible en este proyecto. El acceso a archivos desde Teams/Moodle no incluye un gestor de descarga autenticada. Estos límites se muestran o documentan para no presentar información ficticia como sincronizada.
