# BonsaiDroid (Flutter) 🪴

App para gestionar y documentar la evolución de tus bonsáis: llevar un registro de los cuidados realizados (riego, abonado, poda, etc.) y recibir recomendaciones de tareas mensuales según la especie. Originalmente un puerto de una app nativa Android (Kotlin/Compose) que vivía en este mismo repositorio bajo `app/` — esa implementación nativa alcanzó paridad de funcionalidad con este puerto y fue eliminada; Flutter es ahora la única implementación, dirigida a Android e iOS.

---

## Estado actual

Port de interfaz completo, construido en 4 fases sobre la capa de datos (modelos, base de datos SQLite, catálogo de especies) ya portada previamente:

1. **Navegación principal** — pestañas Bitácora / Mis Plantas / Ajustes, búsqueda y filtrado de trabajos, tarjeta de progreso semanal, altas rápidas.
2. **Diálogos de alta y edición** — planta (con selector de especie y de fecha) y trabajo (selección múltiple de plantas, tipo de tarea, valoración por estrellas).
3. **Ficha de detalle de planta** — pestañas Resumen (calendario de tareas recomendadas, último trabajo por categoría), Cronología (trabajos y fotos combinados) y Fotos.
4. **Ajustes** — tema claro/oscuro/sistema, copia de seguridad (exportar/importar JSON), borrado de datos, recordatorios de cuidado, contacto.
5. **Recordatorios locales** — notificaciones de cuidado (riego, poda, etc.) basadas en el calendario mensual de la especie y la fecha del dispositivo, totalmente offline (sin cuenta ni llamadas de red). Desactivadas por defecto, se activan desde Ajustes, y cada planta puede excluirse individualmente desde su diálogo de alta/edición.

La interfaz está disponible en español (idioma por defecto), inglés, francés e italiano, con selector de idioma real en Ajustes.

---

## Arquitectura

```text
lib/
├── data/                # Modelos, esquema SQLite (sqflite), catálogo de especies y tipos de trabajo,
│                         # y la lógica pura de qué tarea toca por planta/mes (reminder_calculator.dart)
├── state/
│   ├── app_view_model.dart  # Estado único de la app (ChangeNotifier)
│   └── app_scope.dart       # Propagación del estado (InheritedNotifier, sin paquetes externos)
├── theme/                # Paleta de colores y constantes de diseño
├── screens/
│   ├── home/             # Shell de navegación y pestañas Bitácora/Plantas
│   ├── dialogs/          # Diálogos de alta/edición (estilo unificado)
│   ├── plant_detail/     # Ficha de detalle: Resumen/Cronología/Fotos, más el visor de
│   │                     # foto a pantalla completa (zoom y deslizamiento entre fotos)
│   └── settings/         # Pantalla de Ajustes
├── widgets/              # Widgets compartidos (p. ej. StoredImage para fotos/ilustraciones)
├── services/             # reminder_service.dart: único punto de contacto con
│                         # flutter_local_notifications — recordatorios locales, sin red ni cuenta
└── l10n/                 # Cadenas traducidas (ARB) y bindings generados por flutter_gen_l10n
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

## Notas de implementación

Algunas decisiones y desviaciones deliberadas respecto a la app nativa original (ya eliminada del repositorio, ver arriba):

- **Iconos por planta y colores por tipo de trabajo son reales.** La app nativa mostraba siempre el mismo icono genérico por planta y el mismo color por tipo de trabajo — aquí cada planta usa su emoji real y cada tipo de trabajo tiene un color distintivo.
- **Diálogos de alta y edición con un único estilo visual**, en vez de la inconsistencia de la app nativa (diálogos de alta con estilo propio, de edición con el `AlertDialog` genérico de Android).
- **Sin el diálogo de "importar desde portapapeles"**, que en la app nativa existía en el código pero no estaba conectado a ningún botón.
- **Sin telemetría**: la app no recopila ni envía datos de uso, rendimiento ni fallos (Firebase se retiró antes de publicar el repositorio).
- **Recordatorios de cuidado, nuevos frente a la app nativa**: no existían en la implementación
  original. Son locales y offline por diseño (nunca geolocalización ni llamadas a una API del
  clima) — el "según la época del año" viene del calendario mensual de cada especie
  (`SpeciesRegistry`) más la fecha del propio dispositivo. Desactivados por defecto; al activarlos
  se pide el permiso de notificaciones del sistema. Una planta sin especie del catálogo (texto
  libre) no recibe recordatorios todavía — pendiente en `ROADMAP.md`.
