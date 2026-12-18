# Conectar UTP Hub con tus cuentas

Abre **Conectar** en Inicio, Tareas o Anuncios. Las sesiones se guardan cifradas con AES-GCM y una clave del Android Keystore. UTP Hub no recibe la contraseña de Microsoft ni usa un secreto de cliente. Actualmente el almacenamiento seguro y la exportación del calendario están implementados para Android.

## Microsoft Teams

Abrir Teams en el teléfono no concede acceso a sus datos a UTP Hub. Debes autorizar UTP Hub una vez con tu cuenta institucional. Este proyecto no incluye un registro Entra ni un client ID institucional.

1. Abre [Microsoft Entra](https://entra.microsoft.com/) con tu cuenta institucional y entra en **Identidad → Aplicaciones → Registros de aplicaciones → Nuevo registro**. Registra **UTP Hub** para cuentas de tu directorio. Si tu cuenta no puede registrar aplicaciones, solicita el registro al administrador de UTP.
2. Copia **Application (client) ID** y **Directory (tenant) ID**. Si la app permite varios directorios, puedes usar `organizations` como directorio.
3. En **Authentication → Advanced settings**, habilita **Allow public client flows** para el acceso mediante código de dispositivo. No crees ni incluyas un client secret.
4. Añade permisos **delegados** de Microsoft Graph:

   | Permiso | Uso |
   | --- | --- |
   | `User.Read` | Identificar al usuario conectado |
   | `EduRoster.ReadBasic` | Leer los nombres de sus clases |
   | `EduAssignments.ReadBasic` | Leer sus tareas y estados de entrega |
   | `Team.ReadBasic.All` | Consultar los equipos a los que pertenece |
   | `Channel.ReadBasic.All` | Consultar sus canales |
   | `ChannelMessage.Read.All` | Leer avisos publicados en esos canales |
   | `offline_access` | Renovar la sesión sin pedir acceso cada hora |

5. Si la política institucional lo requiere, el administrador debe conceder consentimiento. Si el directorio bloquea el flujo de código de dispositivo, este método requiere una autorización o una alternativa de autenticación aprobada por UTP.
6. En la app introduce ambos identificadores, pulsa **Iniciar sesión con Microsoft**, abre Microsoft, introduce el código mostrado y usa tu cuenta institucional.
7. Regresa a UTP Hub. El panel muestra tareas reales, última consulta y errores de permisos o sesión. Desconectar elimina la sesión y la caché de esa plataforma.

Los identificadores de aplicación y directorio no son contraseñas. Introduce tokens únicamente dentro de la app. La API Education cubre tareas publicadas como asignaciones de clase en Teams; una tarea publicada únicamente como mensaje se verá en avisos, no como una asignación estructurada.

Referencias oficiales: [código de dispositivo](https://learn.microsoft.com/en-us/entra/identity-platform/v2-oauth2-device-code), [tareas del usuario](https://learn.microsoft.com/en-us/graph/api/educationuser-list-assignments?view=graph-rest-1.0), [clases del usuario](https://learn.microsoft.com/en-us/graph/api/educationuser-list-classes?view=graph-rest-1.0), [entregas](https://learn.microsoft.com/en-us/graph/api/educationassignment-list-submissions?view=graph-rest-1.0).

## Moodle

1. Abre `https://virtual.utp.ac.pa/moodle` con tu cuenta.
2. Consulta **Preferencias → Claves de seguridad**, o pulsa **Abrir claves de Moodle UTP** dentro de UTP Hub, y utiliza una clave del servicio móvil con permiso para consultar cursos, asignaciones y entregas. Si no aparece esa opción, pide a UTP que habilite los servicios móviles o un servicio autorizado con las funciones necesarias.
3. Introduce la clave en **Token de Moodle → Conectar Moodle**. La app verifica el usuario antes de guardar la clave.
4. Deben estar disponibles `core_webservice_get_site_info`, `core_enrol_get_users_courses`, `mod_assign_get_assignments` y `mod_assign_get_submission_status`.

Una sesión web de Moodle no sustituye el token del servicio web. Introduce la clave directamente en la app; no la incluyas en el repositorio. [Documentación de servicios móviles de Moodle](https://docs.moodle.org/en/Moodle_Mobile_guide_for_admins).

## Mantener el acceso

- Las credenciales cifradas sobreviven al cierre de la app y al reinicio del teléfono. Actualiza usando `scripts/actualizar-android.sh`; desinstalar borra las cuentas.
- Teams solicita `offline_access`, renueva antes de que venza el acceso y guarda el refresh token más reciente. Si Graph responde 401, intenta renovar y repetir esa consulta una vez. Las sesiones guardadas por la versión anterior siguen siendo compatibles.
- Los errores temporales de red, HTTP 408/429 y determinados errores 5xx se reintentan hasta tres veces con espera creciente. Se respeta `Retry-After` dentro del intento; una espera superior a diez segundos aplaza la consulta a una próxima sincronización. Un fallo temporal conserva las credenciales y la última consulta.
- WorkManager usa espera exponencial desde un minuto cuando falla temporalmente una plataforma. Procesa las consultas exitosas aunque la otra plataforma deba reintentarse. Una cuenta sin conectar o sin permisos no provoca un ciclo de reintentos inmediato.
- La renovación compara la sesión cifrada antes de reemplazarla, bajo un bloqueo compartido por los motores Android. Así no restaura una cuenta desconectada ni sobrescribe un inicio de sesión más reciente.
- Si Microsoft devuelve `invalid_grant` o exige interacción, inicia sesión otra vez desde **Cuentas y sincronización**. Las políticas de UTP, cambios de contraseña y revocaciones pueden exigirlo. [Ciclo de vida de refresh tokens](https://learn.microsoft.com/en-us/entra/identity-platform/refresh-tokens).
- Moodle no ofrece un refresh token en esta conexión: la clave se reutiliza mientras el servidor la acepte. Si vence o se revoca, introduce una nueva. Su vigencia depende del administrador de Moodle; hacer consultas no extiende esa fecha. [Configuración de servicios móviles](https://docs.moodle.org/en/Moodle_Mobile_guide_for_admins).
- En el S24 Ultra, revisa que UTP Hub no esté entre las apps suspendidas y agrégala a **Aplicaciones que nunca se suspenden**, desde los ajustes de batería y límites de uso en segundo plano. La ubicación puede variar según One UI. [Guía de Samsung](https://www.samsung.com/us/support/answer/ANS10003442/). Android sigue controlando cuándo ejecuta el trabajo en segundo plano.

El acceso no tiene una fecha de cierre impuesta por UTP Hub. Su continuidad depende de Internet, la planificación de Android y las autorizaciones de Microsoft y UTP; una revocación requiere volver a autorizar.

## Frecuencia y límites

- Consulta al abrir la app, al volver a ella, al deslizar para actualizar y cada minuto mientras está activa.
- Android programa consultas de tareas cada 15 minutos. Ahorro de batería, suspensión y conectividad pueden retrasarlas: no son notificaciones instantáneas del servidor.
- Cada plataforma conserva su última consulta si la otra falla; una respuesta vacía exitosa sí limpia las tareas de esa plataforma.
- Los avisos leen hasta 50 mensajes recientes por canal para limitar el costo de consulta. Se consultan con la app activa; WorkManager consulta tareas.
- Marcar **HECHO POR TI** es una preferencia local, no entrega trabajos en Moodle o Teams. El estado enviado por el servidor tiene prioridad.
- El horario, Kardex, índice, créditos y saldo son datos locales: no hay conexión implementada con SIU. Moodle y Teams no proporcionan ese Kardex institucional.
- Los cuestionarios de Moodle no están incluidos en `mod_assign`; esta conexión consulta actividades de tipo asignación.
- Los archivos se abren desde las plataformas. No se anuncia como descargado un documento que no existe en el teléfono.
- El calendario compartido incluye el horario local completo, horas de Panamá y 16 repeticiones semanales desde la fecha de exportación. Verifica su vigencia antes de importarlo.
