# UTP Hub

Aplicación móvil desarrollada en Flutter para la centralización y gestión integral de la vida académica de estudiantes de la Universidad Tecnológica de Panamá (UTP). La plataforma unifica horarios de clases, seguimiento de asignaciones (Moodle y Microsoft Teams), cálculo de rendimiento académico, guías de ubicación de aulas y herramientas de productividad en una interfaz optimizada para dispositivos móviles.

---

## Tabla de Contenidos

- [Descripcion General](#descripcion-general)
- [Funcionalidades Principales](#funcionalidades-principales)
- [Arquitectura y Estructura del Proyecto](#arquitectura-y-estructura-del-proyecto)
- [Stack Tecnologico](#stack-tecnologico)
- [Pruebas Automatizadas](#pruebas-automatizadas)
- [Requisitos Previos e Instalacion](#requisitos-previos-e-instalacion)
- [Consideraciones de Datos y Privacidad](#consideraciones-de-datos-y-privacidad)
- [Licencia](#licencia)

---

## Descripcion General

Los estudiantes universitarios suelen interactuar con múltiples plataformas institucionales dispersas: portales web de matrícula, plataformas de tareas como Moodle y canales de comunicación en Microsoft Teams. UTP Hub consolida estos flujos en una sola herramienta móvil, combinando diseño de interfaz moderno con capacidades nativas de Android como widgets de pantalla de inicio, notificaciones locales programadas y procesamiento en segundo plano.

---

## Funcionalidades Principales

### 1. Panel Principal (Dashboard)
- Resumen dinámico del día con indicador de clase en curso y siguiente sesión programada.
- Tarjetas estilo Bento para acceso rápido a tareas pendientes, saldo de matrícula y métricas clave.
- Soporte para cambio de tema claro y oscuro en tiempo de ejecución.

### 2. Horario Academico y Localizacion de Aulas
- Vista organizada por días de la semana con diferenciación visual entre clases teóricas y laboratorios.
- Modal interactivo con detalles del aula física: piso, referencias visuales, edificio (Campus Central Víctor Levi Sasso) e indicaciones de acceso.
- Sincronización con calendario y acceso directo a canales virtuales.

### 3. Gestion de Tareas (Moodle y Teams)
- Lista consolidada de asignaciones provenientes de Moodle y Microsoft Teams.
- Control de estado interactivo (marcar como completada o pendiente) con persistencia local mediante SharedPreferences.
- Clasificación visual por nivel de urgencia según la fecha de vencimiento.
- Enlaces directos para abrir las entregas en sus respectivas aplicaciones o navegadores.

### 4. Modulo Academico y Herramientas de Calculo
- Visualización histórica del Índice Académico acumulado por semestre con gráficas interactivas implementadas con `fl_chart`.
- Simulador de índice futuro para proyectar el impacto de calificaciones esperadas sobre el promedio general.
- Calculadora de nota de examen final para determinar la calificación mínima requerida para aprobar o mantener una meta académica.

### 5. Herramientas Integradas de Productividad
- **Spotlight Search:** Búsqueda rápida en tiempo real para encontrar asignaturas, tareas, aulas o funciones del sistema.
- **Visor PDF Nativo:** Visualización de material didáctico, guías y documentos dentro de la misma aplicación sin dependencias de visores externos.
- **Canvas para Stylus / S-Pen:** Superficie de dibujo táctil para anotaciones rápidas a mano alzada.

### 6. Integracion con el Sistema Operativo
- **Widget de Escritorio (Android):** Sincronización de datos con la pantalla de inicio mediante `home_widget`.
- **Tareas en Segundo Plano:** Monitoreo y actualización periódica mediante `workmanager`.
- **Notificaciones Locales:** Recordatorios automáticos para entregas próximas utilizando `flutter_local_notifications`.

---

## Arquitectura y Estructura del Proyecto

El código está estructurado bajo los principios de **Clean Architecture**, dividiendo responsabilidades en capas desacopladas con flujo unidireccional de dependencias e inyección de dependencias centralizada:

```
lib/
├── core/
│   ├── di/                # Service Locator / Inyección de dependencias (ServiceLocator / sl)
│   ├── errors/            # Clases de fallos y excepciones del sistema (Failure, CacheFailure)
│   ├── services/          # Servicios del sistema operativo (BackgroundSync, WidgetSync, CalendarSync)
│   ├── theme/             # Tokens de diseño y paletas temáticas (AppTheme)
│   └── utils/             # Utilidades de formateo de fechas y lanzamiento de URLs externas
├── data/
│   ├── datasources/       # Fuentes de datos locales y orígenes de información (AcademicLocalDataSource, TaskLocalDataSource)
│   ├── models/            # Modelos y DTOs de datos
│   ├── repositories/      # Implementaciones concretas de repositorios (AcademicRepositoryImpl, CampusRepositoryImpl)
│   ├── campus_data.dart   # Fachada y adaptador para compatibilidad de aulas
│   └── utp_repository.dart# Fachada estática reactiva conectada al contenedor de casos de uso
├── domain/
│   ├── entities/          # Entidades puras de negocio (StudentProfile, ClassSession, AssignmentTask, ClassroomInfo)
│   ├── repositories/      # Contratos e interfaces abstractas (AcademicRepository, CampusRepository)
│   └── usecases/          # Casos de uso de negocio (GetSchedule, GetAssignments, GetClassroomInfo, etc.)
├── presentation/
│   ├── controllers/       # Gestión de estado (TaskController, ThemeController)
│   ├── views/             # Vistas de la interfaz de usuario (Dashboard, Schedule, Moodle, Teams, Academic, etc.)
│   └── widgets/           # Componentes visuales reutilizables (BadgePill, FrostedDock)
└── main.dart              # Inicialización de dependencias, servicios y arranque del aplicativo
```


---

## Stack Tecnologico

- **Lenguaje:** Dart 3.x
- **Framework:** Flutter 3.x
- **Diseno e Interfaz:**
  - Google Fonts (Familia Inter y JetBrains Mono)
  - Phosphor Flutter & Lucide Icons Flutter
  - Sistema de diseno Bento con docks flotantes de efecto esmerilado
- **Graficas y Metricas:** `fl_chart`
- **Persistencia Local:** `shared_preferences`
- **Servicios Nativos Android:**
  - `workmanager` (ejecución periódica en segundo plano)
  - `flutter_local_notifications` (alertas locales de vencimiento)
  - `home_widget` (actualización de AppWidgets en Android)
- **Documentos:** `pdfx` (renderizado nativo de PDFs)
- **Utilidades del Sistema:** `url_launcher`, `intl`

---

## Pruebas Automatizadas

El proyecto incluye pruebas unitarias y de widgets para validar la integridad de la lógica de negocio y la consistencia visual:

- **Pruebas de Controlador (`test/task_controller_test.dart`):** Verifican la persistencia, el cambio de estado de tareas, el parseo de fechas en español y el cálculo de proximidad de entrega.
- **Pruebas de Widgets (`test/widget_test.dart`):** Verifican la inicialización del árbol de widgets, la navegación fluida entre todas las pestañas y la ausencia de desbordamientos (overflows) en resoluciones estándar y pantallas compactas.

Para ejecutar la suite de pruebas:

```bash
flutter test
```

---

## Requisitos Previos e Instalacion

### Requisitos
- Flutter SDK (versión 3.13 o superior)
- Dart SDK compatible
- Android Studio / VS Code con extensiones de Flutter y Dart configuradas
- Dispositivo Android (versión 8.0+) o emulador configurado

### Pasos de Instalacion

1. Clonar el repositorio:
   ```bash
   git clone https://github.com/tu-usuario/utp_hub.git
   cd utp_hub
   ```

2. Instalar dependencias de Flutter:
   ```bash
   flutter pub get
   ```

3. Ejecutar la aplicación en modo desarrollo:
   ```bash
   flutter run
   ```

4. Para generar el paquete de producción (APK):
   ```bash
   flutter build apk --release
   ```

---

## Consideraciones de Datos y Privacidad

Los datos contenidos en el archivo `lib/data/utp_repository.dart` corresponden a una configuración de demostración que emula las estructuras de información de los sistemas universitarios. 

Si planea desplegar o extender este proyecto para uso personal en producción, asegúrese de:
- No versionar credenciales institucionales ni identificadores personales reales.
- Configurar variables de entorno o almacenamiento seguro (`flutter_secure_storage`) para la gestión de sesiones o tokens de autenticación institucional.

---

## Licencia

Distribuido bajo la Licencia MIT.

