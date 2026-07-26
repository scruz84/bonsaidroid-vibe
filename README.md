# BonsaiDroid 🪴

**BonsaiDroid** es una completa y moderna aplicación para Android diseñada para entusiastas del bonsái. Permite gestionar y documentar la evolución de tus plantas, llevar un registro detallado de las actividades realizadas, y recibir recomendaciones de tareas mensuales de cuidado basadas en especies botánicas predefinidas.

La aplicación está construida utilizando las mejores prácticas de desarrollo móvil moderno: **Kotlin**, **Jetpack Compose (Material Design 3)**, arquitectura **MVVM**, base de datos local **Room** para persistencia sin conexión (offline-first) e **Internacionalización** completa.

---

## 🚀 Funcionalidades Principales

*   **Ficha Completa de Bonsáis:** Permite registrar cada planta con su nombre, especie (tipo), fecha de adquisición, edad estimada, origen, notas y estilo.
*   **Enciclopedia de Especies Predefinidas:** Un catálogo integrado de más de 30 especies de bonsáis (Arces, Olmos, Pinos, Juníperos, Olivos, Ficus, etc.) clasificadas botánicamente en:
    *   *Caducos (Deciduous)*
    *   *Coníferas (Conifers)*
    *   *Mediterráneos (Mediterranean)*
    *   *Tropicales / Interior (Tropical)*
*   **Calendarios de Cuidado Dinámicos:** Muestra recomendaciones de cuidado personalizadas (riego, abonado, poda, pinzado, alambrado, trasplante, etc.) específicas para la especie de tu bonsái y el mes actual del año.
*   **Cronología y Diario de Trabajo:** Permite registrar cada acción de mantenimiento (riego, alambrado, poda, tratamiento fitosanitario, etc.) creando un histórico temporal y ordenado para ver qué cuidados ha recibido la planta en su historia.
*   **Fotos de Evolución:** Un registro visual cronológico. Puedes subir fotos directamente desde la galería, usar la cámara del dispositivo o seleccionar una de nuestras bellas ilustraciones vectoriales integradas para personalizar el avatar.
*   **Campos de Texto Inteligentes:** Todos los campos de texto tienen habilitada la autocapitalización de oraciones por defecto para una escritura más cómoda y profesional.
*   **Selector de Calendario Moderno:** La selección de fechas en todos los formularios utiliza componentes modernos de Jetpack Compose (`DatePicker` y `DatePickerDialog`), garantizando una selección fluida, atractiva y 100% libre de cuelgues por incompatibilidades de contexto en diálogos de Compose.
*   **Telemetría y Privacidad:** Integración con Firebase Crashlytics y Performance Monitoring para monitorizar de forma anónima la estabilidad y el rendimiento de la aplicación. Se incluye un conmutador de privacidad en la pantalla de configuración para activar o desactivar este envío de manera totalmente voluntaria.
*   **Opción de Contacto Directo:** Añadido un botón de soporte en la sección de configuración para enviar correos directamente a `sergio.applications@gmail.com`.
*   **Internacionalización Completa:** Traducción nativa adaptativa a 4 idiomas principales:
    *   🇪🇸 **Español**
    *   🇺🇸 **Inglés**
    *   🇫🇷 **Francés**
    *   🇮🇹 **Italiano**
*   **Diseño Moderno y Accesible:** Interfaz visual atractiva basada en Material 3, con transiciones suaves, soporte táctil optimizado (Touch Targets de mínimo 48dp) y manejo cuidadoso del color.

---

## 📂 Estructura del Código

El proyecto sigue una arquitectura **MVVM (Model-View-ViewModel)** limpia y modular, lo que facilita su mantenimiento y extensión:

```text
/app/src/main/java/org/bergidum/bonsaidroid/
│
├── MainActivity.kt                # Punto de entrada principal. Gestiona las vistas (Composables),
│                                  # diálogos de usuario, estados de navegación y renderizado.
│
├── data/                          # Capa de Datos (Modelos, Base de Datos, DAO y Repositorios)
│   ├── BonsaiSpecies.kt           # Catálogo de especies botánicas predefinidas, sus nombres localizados
│   │                              # y sus calendarios anuales de tareas recomendadas.
│   ├── WorkTaskType.kt            # Catálogo de tipos de tareas de trabajo (riego, poda, etc.) con sus
│   │                              # strings traducibles, colores y emojis asociados.
│   ├── PlantEntities.kt           # Entidades de Room (Esquemas/Tablas SQLite: Plant, PlantLog, PlantPhoto).
│   ├── PlantDao.kt                # Objeto de Acceso a Datos (DAO). Consultas, inserciones y borrados en SQLite.
│   ├── PlantDatabase.kt           # Configuración e instanciación de la Base de Datos local Room.
│   └── PlantRepository.kt         # Abstracción limpia que actúa como único mediador de datos entre la UI y la DB.
│
└── ui/                            # Capa de Presentación (Interfaz de Usuario)
    ├── PlantViewModel.kt          # ViewModel de la aplicación. Maneja el estado de la UI de forma reactiva,
    │                              # ejecuta operaciones asíncronas mediante Corrutinas y expone flujos de datos (StateFlow).
    └── theme/                     # Sistema de Diseño Material 3
        ├── Color.kt               # Paleta de colores consistente, moderna y natural.
        ├── Theme.kt               # Configuración del tema de la aplicación (Edge-to-Edge, esquemas de color).
        └── Type.kt                # Definición de tipografías y escalas de texto legibles.
```

Además, en `/app/src/main/res/` se ubican los recursos no-código del proyecto:
*   `values/strings.xml`, `values-en/strings.xml`, `values-fr/strings.xml`, `values-it/strings.xml`: Archivos de traducción donde residen de forma ordenada todos los textos de la interfaz.
*   `drawable/` y `mipmap/`: Vectores e imágenes, incluyendo los iconos adaptativos del lanzador.

---

## 🛠️ ¿Cómo está organizado el proyecto? (Explicación para no iniciados en Gradle)

Si eres nuevo en el desarrollo de Android y no entiendes qué es **Gradle** o para qué sirven esos archivos con extensión `.gradle.kts`, aquí tienes una guía sencilla:

### ¿Qué es Gradle?
Imagina que desarrollar una aplicación es como cocinar un plato complejo. Tú escribes las instrucciones en código Kotlin (los ingredientes principales), pero necesitas a un "chef robot" que se encargue de:
1.  Buscar y descargar las herramientas e ingredientes adicionales que no quieres inventar tú (como un motor de base de datos o herramientas de diseño de Google).
2.  Unir todo el código, las imágenes y las traducciones de forma ordenada.
3.  Empaquetarlo todo en un único archivo instalable (`.apk`) listo para tu móvil.

**Ese chef robot es Gradle.** Y para saber cómo cocinar tu app, lee unos archivos de configuración específicos.

### Guía de Archivos de Configuración de Gradle:

1.  **`settings.gradle.kts` (Ajustes del proyecto)**
    *   *¿Qué hace?* Define el nombre general del proyecto (`bonsaidroid`) e indica qué partes o módulos independientes lo componen. En esta app, indica que hay un módulo principal llamado `:app`.

2.  **`build.gradle.kts` (Nivel Raíz)**
    *   *¿Qué hace?* Es una configuración global. No añade código a la aplicación, pero le dice a Gradle qué herramientas generales (llamadas *Plugins*) va a necesitar para construir el proyecto y de dónde debe descargarlos.

3.  **`app/build.gradle.kts` (Nivel de Módulo)**
    *   *¿Qué hace?* Esta es la "receta detallada" para construir tu app concreta. Aquí se definen aspectos como:
        *   **`applicationId`**: El identificador único de la app (como el DNI o pasaporte de tu app en el mundo Android).
        *   **`compileSdk` y `minSdk`**: Qué versión de Android se usa para compilar y cuál es la versión más antigua de móvil Android que puede instalarla.
        *   **`dependencies` (Dependencias)**: El listado de librerías externas que usa el proyecto (por ejemplo, la base de datos *Room* de Google, la librería *Coil* para mostrar imágenes, o la suite *Jetpack Compose* para dibujar la interfaz).

4.  **`gradle/libs.versions.toml` (Catálogo de Versiones)**
    *   *¿Qué hace?* Es como una agenda de contactos centralizada. En lugar de escribir el número de versión de cada librería directamente en la receta (`app/build.gradle.kts`), los registramos todos en este archivo central. Así, si queremos actualizar una versión, lo hacemos en un solo lugar y todo el proyecto se actualiza automáticamente.

5.  **`gradle.properties` (Propiedades de rendimiento)**
    *   *¿Qué hace?* Contiene ajustes de bajo nivel para configurar cómo funciona el robot Gradle en tu ordenador (por ejemplo, cuánta memoria RAM puede usar para compilar la app más rápido).

---

## 🧪 Pruebas Automatizadas

La aplicación cuenta con pruebas de unidad automatizadas localizadas en:
`/app/src/test/java/org/bergidum/bonsaidroid/ExampleUnitTest.kt`

Estas pruebas verifican:
1.  La consistencia del registro de especies (`BonsaiSpeciesRegistry`).
2.  La integridad de los meses asignados a cada tarea de cuidado (valores entre 0 y 11).
3.  La correcta configuración y existencia de los IDs de recursos de texto localizados para cada especie predefinida, garantizando que ninguna traducción falle en tiempo de ejecución.
