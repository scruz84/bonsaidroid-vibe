// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get btnCancel => 'Cancelar';

  @override
  String get btnSave => 'Guardar Cambios';

  @override
  String get btnSavePlant => 'Guardar Planta';

  @override
  String get btnRegister => 'Registrar';

  @override
  String get btnDelete => 'Eliminar';

  @override
  String get btnEdit => 'Editar';

  @override
  String get btnUnderstood => 'Entendido';

  @override
  String get btnRegisterWork => 'Registrar trabajo';

  @override
  String get btnAddPhoto => 'Añadir Foto';

  @override
  String get btnAddPlant => 'Añadir Planta';

  @override
  String get btnRegisterFirstJob => 'Registrar Primer Trabajo';

  @override
  String get btnAddFirstPlant => 'Añadir Mi Primera Planta';

  @override
  String get btnRemoveCurrentProfilePhoto => 'Quitar foto de perfil actual';

  @override
  String get btnGallery => 'Galería';

  @override
  String get btnCamera => 'Cámara';

  @override
  String get btnDeleteAllConfirm => 'Borrar todo';

  @override
  String get dialogAddLogTitle => 'Registrar Trabajo';

  @override
  String get dialogAddPhotoTitle => 'Añadir Foto de Evolución';

  @override
  String get dialogAddPlantTitle => 'Añadir Nueva Planta';

  @override
  String get editLogTitle => 'Editar Trabajo';

  @override
  String get editPhotoTitle => 'Editar Foto';

  @override
  String get editPlantTitle => 'Editar Planta';

  @override
  String get changeProfilePhotoTitle => 'Cambiar foto de perfil';

  @override
  String get speciesPickerTitle => 'Seleccionar Especie de Bonsái';

  @override
  String get dialogAddLogPlantsLabel => 'Selecciona una o varias Plantas';

  @override
  String get dialogAddLogTypeLabel => 'Tipo de Trabajo';

  @override
  String get dialogAddLogDateLabel => 'Fecha del trabajo (DD/MM/AAAA)';

  @override
  String get dialogAddLogHealthLabel => 'Estado de salud de la planta';

  @override
  String get dialogAddLogNotesLabel => 'Notas / Detalles del trabajo';

  @override
  String get dialogAddLogNotesPlaceholder =>
      'ej. Añadido abono, regado abundante.';

  @override
  String dialogAddLogSelectAll(int count) {
    return 'Todas ($count)';
  }

  @override
  String get dialogAddLogDeselectAll => 'Desmarcar todas';

  @override
  String get photoDateLabel => 'Fecha de la foto';

  @override
  String get dialogAddPhotoNotesLabel => 'Notas de evolución o trabajos';

  @override
  String get dialogAddPhotoNotesPlaceholder =>
      'Escribe una nota para esta foto...';

  @override
  String get dialogAddPlantNameLabel => 'Nombre (ej. Monstera del Salón)';

  @override
  String get dialogAddPlantNamePlaceholder => 'Ficus, Aloe, etc.';

  @override
  String get dialogAddPlantTypeLabel =>
      'Especie/Variedad (ej. Monstera Deliciosa)';

  @override
  String get dialogAddPlantStyleLabel => 'Estilo (ej. Chokkan, Moyogi)';

  @override
  String get dialogAddPlantStylePlaceholder =>
      'Formal erecto, informal erecto, etc.';

  @override
  String get dialogAddPlantLocationLabel =>
      'Ubicación (ej. Terraza, Interior, Balcón)';

  @override
  String get dialogAddPlantAcquiredDateLabel =>
      'Fecha de obtención (DD/MM/AAAA)';

  @override
  String get dialogAddPlantPurchaseLocationLabel =>
      'Lugar de compra (ej. Vivero El Bonsái)';

  @override
  String get dialogAddPlantPriceLabel => 'Precio (€)';

  @override
  String get dialogAddPlantNotesLabel =>
      'Notas iniciales (ej. Cuidados especiales)';

  @override
  String get speciesPickerSearch => 'Buscar especie (ej. Arce, Olmo, Pino...)';

  @override
  String get speciesPickerEmpty => 'No se encontraron especies';

  @override
  String accessibilityStarRating(int count) {
    return 'Puntuar $count estrellas';
  }

  @override
  String get accessibilityDeletePlant => 'Eliminar planta';

  @override
  String get accessibilityEditPlant => 'Editar planta';

  @override
  String get accessibilityViewHistory => 'Ver historial';

  @override
  String get titleLogbook => 'Bitácora';

  @override
  String get subtitleLogbook => 'Resumen de trabajos realizados';

  @override
  String get titlePlants => 'Mis Plantas';

  @override
  String get subtitlePlants => 'Colección de plantas de tu jardín';

  @override
  String get titleSettings => 'Ajustes';

  @override
  String get subtitleSettings => 'Gestión y copia de seguridad de tus datos';

  @override
  String get tabHome => 'Inicio';

  @override
  String get tabPlants => 'Plantas';

  @override
  String get tabSettings => 'Ajustes';

  @override
  String get toastNeedPlantFirst =>
      'Añade una planta primero antes de registrar un trabajo';

  @override
  String get searchPlaceholder => 'Buscar por planta o notas...';

  @override
  String get titleFilterJobs => 'Filtrar trabajos';

  @override
  String get filterAll => 'Todos';

  @override
  String get emptyLogsTitle => 'No hay trabajos registrados';

  @override
  String get emptyLogsDescHasPlants =>
      'Registra tu primer riego, abonado o poda para llevar la bitácora de tus plantas al día.';

  @override
  String get emptyLogsDescNoPlants =>
      'Primero debes registrar alguna planta para empezar a anotar trabajos sobre ella.';

  @override
  String get dialogDeleteLogTitle => '¿Eliminar trabajo?';

  @override
  String dialogDeleteLogMessage(String name) {
    return '¿Estás seguro de que deseas eliminar este registro de trabajo de $name?';
  }

  @override
  String filterByPlant(String name) {
    return 'Filtrando por: $name';
  }

  @override
  String get emptyPlantsTitle => 'Tu jardín está vacío';

  @override
  String get emptyPlantsDesc =>
      'Agrega tus plantas para llevar un control estricto de sus riegos, abonos y podas.';

  @override
  String get dialogDeletePlantTitle => '¿Eliminar planta?';

  @override
  String dialogDeletePlantMessage(String name) {
    return '¿Estás seguro de que deseas eliminar la planta \"$name\"? Esta acción no se puede deshacer.';
  }

  @override
  String toastQuickActionSuccess(String task, String plant) {
    return '¡Registrado: $task para $plant! 💚';
  }

  @override
  String get titleHomeSummary => 'Resumen';

  @override
  String get statPlantsLabel => 'Plantas';

  @override
  String get statWorksThisWeekLabel => 'Trabajos esta semana';

  @override
  String get statWateringWarningsLabel => 'Riegos pendientes';

  @override
  String get plantNoType => 'Especie no especificada';

  @override
  String get plantNoLocation => 'Sin ubicación';

  @override
  String get plantNoWateringLogged => 'Sin riego registrado';

  @override
  String get accessibilityWateringOverdue =>
      'Riego atrasado respecto a la media';

  @override
  String get titleQuickRegister => 'Registro rápido';

  @override
  String get viewDetails => 'Ver detalles';

  @override
  String get dateToday => 'Hoy';

  @override
  String get dateYesterday => 'Ayer';

  @override
  String get titleWorkHistory => 'Cronología de trabajos';

  @override
  String get emptyHistoryDesc =>
      'No hay trabajos registrados en la cronología de esta planta.';

  @override
  String get dialogDeletePhotoTitle => '¿Eliminar foto?';

  @override
  String get dialogDeletePhotoMessage =>
      '¿Estás seguro de que deseas eliminar esta foto de evolución?';

  @override
  String get titleBonsaiPhotos => 'Fotos y Evolución';

  @override
  String get emptyPhotosDesc =>
      'No hay fotos de evolución registradas. Añade una para empezar a documentar visualmente el desarrollo de tu bonsái.';

  @override
  String get toastProfilePhotoUpdated => 'Foto de perfil actualizada 🖼️';

  @override
  String get setAsProfilePhoto => 'Establecer como perfil';

  @override
  String get selectFromEvolutionPhotos =>
      'Seleccionar de tus fotos de evolución:';

  @override
  String get noEvolutionPhotosAvailable =>
      'No hay fotos de evolución disponibles. Añade fotos de evolución para seleccionarlas como foto de perfil.';

  @override
  String get tabSummary => 'Resumen';

  @override
  String get tabChronology => 'Cronología';

  @override
  String get tabPhotos => 'Fotos';

  @override
  String get lastWorkByType => 'Último trabajo por categoría';

  @override
  String get plantAcquiredDateLabel => 'Fecha de obtención';

  @override
  String get plantLocationLabel => 'Ubicación';

  @override
  String recommendedTasksTitle(String month) {
    return 'Tareas Recomendadas ($month)';
  }

  @override
  String recommendedTasksDesc(String species, String scientific) {
    return 'Calendario específico para $species ($scientific):';
  }

  @override
  String get recommendedTasksFallback =>
      'Edita la planta y elige una especie de bonsái predefinida para ver sus tareas recomendadas de este mes.';

  @override
  String get noWorkRecorded => 'Sin registros aún';

  @override
  String get quickLogTooltip => 'Registro rápido';

  @override
  String get settingsSectionLanguage => 'Idioma';

  @override
  String get settingsSectionTheme => 'Apariencia y Tema';

  @override
  String get settingsSectionData => 'Gestión de Datos (Migración)';

  @override
  String get settingsBtnExportFile => 'Exportar a Archivo';

  @override
  String get settingsDescExportFile =>
      'Guarda un archivo de copia de seguridad (con tus fotos incluidas) en tu dispositivo para transferirlo a otro móvil';

  @override
  String get settingsBtnImportFile => 'Importar desde Archivo';

  @override
  String get settingsDescImportFile =>
      'Selecciona un archivo de copia de seguridad previamente exportado para recuperar tus datos';

  @override
  String get settingsBtnClearAll => 'Borrar Toda la Base de Datos';

  @override
  String get settingsDescClearAll =>
      'Elimina de forma permanente todas las plantas y registros de tu teléfono';

  @override
  String get settingsSectionContact => 'Soporte y Contacto';

  @override
  String get settingsBtnContact => 'Contactar por Email';

  @override
  String settingsDescContact(String email) {
    return 'Envía tus comentarios o problemas a $email';
  }

  @override
  String get toastExportSuccess => 'Copia de seguridad exportada correctamente';

  @override
  String toastErrorPrefix(String error) {
    return 'Error: $error';
  }

  @override
  String get toastImportSuccess => 'Datos importados correctamente';

  @override
  String get dialogClearConfirmTitle => '¿Borrar todos los datos?';

  @override
  String get dialogClearConfirmMessage =>
      'Esta acción eliminará permanentemente todas las plantas, registros y fotos. No se puede deshacer.';

  @override
  String get toastClearSuccess => 'Todos los datos han sido eliminados';

  @override
  String get toastNoEmailClient => 'No se encontró un cliente de correo';

  @override
  String get exportBackupDialogTitle => 'Exportar copia de seguridad';

  @override
  String get importBackupDialogTitle => 'Importar copia de seguridad';

  @override
  String get settingsLanguageTitle => 'Idioma de la aplicación';

  @override
  String get settingsLanguageDesc => 'Selecciona el idioma de la interfaz';

  @override
  String get langOptionSystem => 'Sistema';

  @override
  String get langOptionEs => 'Español';

  @override
  String get langOptionEn => 'English';

  @override
  String get langOptionFr => 'Français';

  @override
  String get langOptionIt => 'Italiano';

  @override
  String get settingsThemeTitle => 'Tema de la aplicación';

  @override
  String get settingsThemeDesc => 'Elige la apariencia visual de la aplicación';

  @override
  String get themeOptionSystem => 'Sistema';

  @override
  String get themeOptionLight => 'Claro';

  @override
  String get themeOptionDark => 'Oscuro';

  @override
  String get taskTypeWatering => 'Riego';

  @override
  String get taskTypeFertilizing => 'Abonado';

  @override
  String get taskTypePruning => 'Poda';

  @override
  String get taskTypePinching => 'Pinzado';

  @override
  String get taskTypeWiring => 'Alambrado';

  @override
  String get taskTypeDefoliation => 'Defoliado';

  @override
  String get taskTypeRepotting => 'Transplante';

  @override
  String get taskTypeCleaning => 'Limpieza';

  @override
  String get taskTypeWoodwork => 'Trabajo en madera';

  @override
  String get taskTypeSpraying => 'Fumigado';

  @override
  String get taskTypeOther => 'Otro';

  @override
  String get updateAvailableTitle => 'Nueva versión disponible';

  @override
  String updateAvailableDesc(String version, int build) {
    return 'BonsaiDroid $version (build $build) ya está publicada. Descarga el APK e instálalo encima de la app actual.';
  }

  @override
  String get btnDownloadUpdate => 'Descargar';

  @override
  String get btnDismissUpdate => 'Ahora no';

  @override
  String get settingsSectionUpdates => 'Actualizaciones';

  @override
  String get settingsBtnUpdateAvailable => 'Descargar actualización';

  @override
  String settingsDescUpdateAvailable(int build, String installed) {
    return 'Build $build disponible (tienes $installed)';
  }

  @override
  String get settingsBtnCheckUpdates => 'Buscar actualizaciones';

  @override
  String settingsDescCheckUpdates(String installed) {
    return 'Versión instalada: $installed';
  }

  @override
  String get toastUpToDate => 'Ya tienes la última versión';

  @override
  String get toastUpdateCheckFailed =>
      'No se pudo comprobar. Revisa tu conexión a internet.';

  @override
  String get toastCannotOpenLink => 'No se pudo abrir el enlace';
}
