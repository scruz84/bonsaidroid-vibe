# BonsaiDroid (Flutter) 🪴

Port en Flutter de **BonsaiDroid**, la app nativa Android de este mismo repositorio (`../app`). Mismo propósito: gestionar y documentar la evolución de tus bonsáis, llevar un registro de los cuidados realizados (riego, abonado, poda, etc.) y recibir recomendaciones de tareas mensuales según la especie.

---

## Estado actual

Port de interfaz completo, construido en 4 fases sobre la capa de datos (modelos, base de datos SQLite, catálogo de especies) ya portada previamente:

1. **Navegación principal** — pestañas Bitácora / Mis Plantas / Ajustes, búsqueda y filtrado de trabajos, tarjeta de progreso semanal, altas rápidas.
2. **Diálogos de alta y edición** — planta (con selector de especie y de fecha) y trabajo (selección múltiple de plantas, tipo de tarea, valoración por estrellas).
3. **Ficha de detalle de planta** — pestañas Resumen (calendario de tareas recomendadas, último trabajo por categoría), Cronología (trabajos y fotos combinados) y Fotos.
4. **Ajustes** — tema claro/oscuro/sistema, copia de seguridad (exportar/importar JSON), borrado de datos, telemetría, contacto.

La interfaz está solo en español por ahora — ver [Diferencias con la app nativa](#diferencias-con-la-app-nativa).

---

## Arquitectura

```text
lib/
├── data/                # Modelos, esquema SQLite (sqflite), catálogo de especies y tipos de
│                         # trabajo — puerto directo de app/src/.../data/
├── state/
│   ├── app_view_model.dart  # Estado único de la app (ChangeNotifier), como el PlantViewModel nativo
│   └── app_scope.dart       # Propagación del estado (InheritedNotifier, sin paquetes externos)
├── theme/                # Paleta de colores y constantes de diseño, portadas de ui/theme/
├── screens/
│   ├── home/             # Shell de navegación y pestañas Bitácora/Plantas
│   ├── dialogs/          # Diálogos de alta/edición (estilo unificado)
│   ├── plant_detail/     # Ficha de detalle con sus 3 pestañas
│   └── settings/         # Pantalla de Ajustes
└── widgets/              # Widgets compartidos (p. ej. StoredImage para fotos/ilustraciones)
```

No se usa ninguna librería de gestión de estado ni de navegación externa: la navegación por pestañas es un simple índice de estado (como en la app nativa, que tampoco usa Compose Navigation), y el estado compartido se propaga con un `InheritedNotifier` propio.

---

## Cómo ejecutar

```bash
flutter pub get              # instalar dependencias
flutter run                  # ejecutar en un dispositivo/emulador conectado
flutter test                 # ejecutar las pruebas de widgets
flutter analyze              # análisis estático
```

---

## Diferencias con la app nativa

Port fiel al look & feel y las funcionalidades de la app nativa, con algunas desviaciones deliberadas:

- **Iconos por planta y colores por tipo de trabajo son reales.** En la app nativa, cada planta mostraba siempre el mismo icono genérico y cada tipo de trabajo el mismo color — aquí cada planta usa su emoji real y cada tipo de trabajo tiene un color distintivo.
- **El porcentaje de "Progreso Semanal" se calcula correctamente** sobre los trabajos de los últimos 7 días (en la nativa, el contador usaba la ventana semanal pero el porcentaje se calculaba sobre todo el histórico).
- **Diálogos de alta y edición con un único estilo visual**, en vez de la inconsistencia de la app nativa (diálogos de alta con estilo propio, de edición con el `AlertDialog` genérico de Android).
- **Sin relleno automático de fecha por EXIF** al añadir una foto desde la galería (la fecha siempre parte de hoy, editable).
- **Sin el diálogo de "importar desde portapapeles"**, que en la app nativa existía en el código pero no estaba conectado a ningún botón.
- **El interruptor de telemetría persiste la preferencia pero no envía nada todavía** — este proyecto Flutter no tiene Firebase configurado aún.
