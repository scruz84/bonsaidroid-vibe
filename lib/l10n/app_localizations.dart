import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_it.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('it'),
  ];

  /// Cancel button
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get btnCancel;

  /// No description provided for @btnSave.
  ///
  /// In es, this message translates to:
  /// **'Guardar Cambios'**
  String get btnSave;

  /// No description provided for @btnSavePlant.
  ///
  /// In es, this message translates to:
  /// **'Guardar Planta'**
  String get btnSavePlant;

  /// No description provided for @btnRegister.
  ///
  /// In es, this message translates to:
  /// **'Registrar'**
  String get btnRegister;

  /// No description provided for @btnDelete.
  ///
  /// In es, this message translates to:
  /// **'Eliminar'**
  String get btnDelete;

  /// No description provided for @btnEdit.
  ///
  /// In es, this message translates to:
  /// **'Editar'**
  String get btnEdit;

  /// No description provided for @btnUnderstood.
  ///
  /// In es, this message translates to:
  /// **'Entendido'**
  String get btnUnderstood;

  /// No description provided for @btnRegisterWork.
  ///
  /// In es, this message translates to:
  /// **'Registrar trabajo'**
  String get btnRegisterWork;

  /// No description provided for @btnAddPhoto.
  ///
  /// In es, this message translates to:
  /// **'Añadir Foto'**
  String get btnAddPhoto;

  /// No description provided for @btnAddPlant.
  ///
  /// In es, this message translates to:
  /// **'Añadir Planta'**
  String get btnAddPlant;

  /// No description provided for @btnRegisterFirstJob.
  ///
  /// In es, this message translates to:
  /// **'Registrar Primer Trabajo'**
  String get btnRegisterFirstJob;

  /// No description provided for @btnAddFirstPlant.
  ///
  /// In es, this message translates to:
  /// **'Añadir Mi Primera Planta'**
  String get btnAddFirstPlant;

  /// No description provided for @btnRemoveCurrentProfilePhoto.
  ///
  /// In es, this message translates to:
  /// **'Quitar foto de perfil actual'**
  String get btnRemoveCurrentProfilePhoto;

  /// No description provided for @btnGallery.
  ///
  /// In es, this message translates to:
  /// **'Galería'**
  String get btnGallery;

  /// No description provided for @btnCamera.
  ///
  /// In es, this message translates to:
  /// **'Cámara'**
  String get btnCamera;

  /// No description provided for @btnDeleteAllConfirm.
  ///
  /// In es, this message translates to:
  /// **'Borrar todo'**
  String get btnDeleteAllConfirm;

  /// No description provided for @dialogAddLogTitle.
  ///
  /// In es, this message translates to:
  /// **'Registrar Trabajo'**
  String get dialogAddLogTitle;

  /// No description provided for @dialogAddPhotoTitle.
  ///
  /// In es, this message translates to:
  /// **'Añadir Foto de Evolución'**
  String get dialogAddPhotoTitle;

  /// No description provided for @dialogAddPlantTitle.
  ///
  /// In es, this message translates to:
  /// **'Añadir Nueva Planta'**
  String get dialogAddPlantTitle;

  /// No description provided for @editLogTitle.
  ///
  /// In es, this message translates to:
  /// **'Editar Trabajo'**
  String get editLogTitle;

  /// No description provided for @editPhotoTitle.
  ///
  /// In es, this message translates to:
  /// **'Editar Foto'**
  String get editPhotoTitle;

  /// No description provided for @editPlantTitle.
  ///
  /// In es, this message translates to:
  /// **'Editar Planta'**
  String get editPlantTitle;

  /// No description provided for @changeProfilePhotoTitle.
  ///
  /// In es, this message translates to:
  /// **'Cambiar foto de perfil'**
  String get changeProfilePhotoTitle;

  /// No description provided for @speciesPickerTitle.
  ///
  /// In es, this message translates to:
  /// **'Seleccionar Especie de Bonsái'**
  String get speciesPickerTitle;

  /// No description provided for @dialogAddLogPlantsLabel.
  ///
  /// In es, this message translates to:
  /// **'Selecciona una o varias Plantas'**
  String get dialogAddLogPlantsLabel;

  /// No description provided for @dialogAddLogTypeLabel.
  ///
  /// In es, this message translates to:
  /// **'Tipo de Trabajo'**
  String get dialogAddLogTypeLabel;

  /// No description provided for @dialogAddLogDateLabel.
  ///
  /// In es, this message translates to:
  /// **'Fecha del trabajo (DD/MM/AAAA)'**
  String get dialogAddLogDateLabel;

  /// No description provided for @dialogAddLogHealthLabel.
  ///
  /// In es, this message translates to:
  /// **'Estado de salud de la planta'**
  String get dialogAddLogHealthLabel;

  /// No description provided for @dialogAddLogNotesLabel.
  ///
  /// In es, this message translates to:
  /// **'Notas / Detalles del trabajo'**
  String get dialogAddLogNotesLabel;

  /// No description provided for @dialogAddLogNotesPlaceholder.
  ///
  /// In es, this message translates to:
  /// **'ej. Añadido abono, regado abundante.'**
  String get dialogAddLogNotesPlaceholder;

  /// No description provided for @dialogAddLogSelectAll.
  ///
  /// In es, this message translates to:
  /// **'Todas ({count})'**
  String dialogAddLogSelectAll(int count);

  /// No description provided for @dialogAddLogDeselectAll.
  ///
  /// In es, this message translates to:
  /// **'Desmarcar todas'**
  String get dialogAddLogDeselectAll;

  /// No description provided for @photoDateLabel.
  ///
  /// In es, this message translates to:
  /// **'Fecha de la foto'**
  String get photoDateLabel;

  /// No description provided for @dialogAddPhotoNotesLabel.
  ///
  /// In es, this message translates to:
  /// **'Notas de evolución o trabajos'**
  String get dialogAddPhotoNotesLabel;

  /// No description provided for @dialogAddPhotoNotesPlaceholder.
  ///
  /// In es, this message translates to:
  /// **'Escribe una nota para esta foto...'**
  String get dialogAddPhotoNotesPlaceholder;

  /// No description provided for @dialogAddPlantNameLabel.
  ///
  /// In es, this message translates to:
  /// **'Nombre (ej. Monstera del Salón)'**
  String get dialogAddPlantNameLabel;

  /// No description provided for @dialogAddPlantNamePlaceholder.
  ///
  /// In es, this message translates to:
  /// **'Ficus, Aloe, etc.'**
  String get dialogAddPlantNamePlaceholder;

  /// No description provided for @dialogAddPlantTypeLabel.
  ///
  /// In es, this message translates to:
  /// **'Especie/Variedad (ej. Monstera Deliciosa)'**
  String get dialogAddPlantTypeLabel;

  /// No description provided for @dialogAddPlantStyleLabel.
  ///
  /// In es, this message translates to:
  /// **'Estilo (ej. Chokkan, Moyogi)'**
  String get dialogAddPlantStyleLabel;

  /// No description provided for @dialogAddPlantStylePlaceholder.
  ///
  /// In es, this message translates to:
  /// **'Formal erecto, informal erecto, etc.'**
  String get dialogAddPlantStylePlaceholder;

  /// No description provided for @dialogAddPlantLocationLabel.
  ///
  /// In es, this message translates to:
  /// **'Ubicación (ej. Terraza, Interior, Balcón)'**
  String get dialogAddPlantLocationLabel;

  /// No description provided for @dialogAddPlantAcquiredDateLabel.
  ///
  /// In es, this message translates to:
  /// **'Fecha de obtención (DD/MM/AAAA)'**
  String get dialogAddPlantAcquiredDateLabel;

  /// No description provided for @dialogAddPlantPurchaseLocationLabel.
  ///
  /// In es, this message translates to:
  /// **'Lugar de compra (ej. Vivero El Bonsái)'**
  String get dialogAddPlantPurchaseLocationLabel;

  /// No description provided for @dialogAddPlantPriceLabel.
  ///
  /// In es, this message translates to:
  /// **'Precio (€)'**
  String get dialogAddPlantPriceLabel;

  /// No description provided for @dialogAddPlantNotesLabel.
  ///
  /// In es, this message translates to:
  /// **'Notas iniciales (ej. Cuidados especiales)'**
  String get dialogAddPlantNotesLabel;

  /// No description provided for @speciesPickerSearch.
  ///
  /// In es, this message translates to:
  /// **'Buscar especie (ej. Arce, Olmo, Pino...)'**
  String get speciesPickerSearch;

  /// No description provided for @speciesPickerEmpty.
  ///
  /// In es, this message translates to:
  /// **'No se encontraron especies'**
  String get speciesPickerEmpty;

  /// No description provided for @accessibilityStarRating.
  ///
  /// In es, this message translates to:
  /// **'Puntuar {count} estrellas'**
  String accessibilityStarRating(int count);

  /// No description provided for @accessibilityDeletePlant.
  ///
  /// In es, this message translates to:
  /// **'Eliminar planta'**
  String get accessibilityDeletePlant;

  /// No description provided for @accessibilityEditPlant.
  ///
  /// In es, this message translates to:
  /// **'Editar planta'**
  String get accessibilityEditPlant;

  /// No description provided for @accessibilityViewHistory.
  ///
  /// In es, this message translates to:
  /// **'Ver historial'**
  String get accessibilityViewHistory;

  /// No description provided for @titleLogbook.
  ///
  /// In es, this message translates to:
  /// **'Bitácora'**
  String get titleLogbook;

  /// No description provided for @subtitleLogbook.
  ///
  /// In es, this message translates to:
  /// **'Resumen de trabajos realizados'**
  String get subtitleLogbook;

  /// No description provided for @titlePlants.
  ///
  /// In es, this message translates to:
  /// **'Mis Plantas'**
  String get titlePlants;

  /// No description provided for @subtitlePlants.
  ///
  /// In es, this message translates to:
  /// **'Colección de plantas de tu jardín'**
  String get subtitlePlants;

  /// No description provided for @titleSettings.
  ///
  /// In es, this message translates to:
  /// **'Ajustes'**
  String get titleSettings;

  /// No description provided for @subtitleSettings.
  ///
  /// In es, this message translates to:
  /// **'Gestión y copia de seguridad de tus datos'**
  String get subtitleSettings;

  /// No description provided for @tabHome.
  ///
  /// In es, this message translates to:
  /// **'Inicio'**
  String get tabHome;

  /// No description provided for @tabPlants.
  ///
  /// In es, this message translates to:
  /// **'Plantas'**
  String get tabPlants;

  /// No description provided for @tabSettings.
  ///
  /// In es, this message translates to:
  /// **'Ajustes'**
  String get tabSettings;

  /// No description provided for @toastNeedPlantFirst.
  ///
  /// In es, this message translates to:
  /// **'Añade una planta primero antes de registrar un trabajo'**
  String get toastNeedPlantFirst;

  /// No description provided for @searchPlaceholder.
  ///
  /// In es, this message translates to:
  /// **'Buscar por planta o notas...'**
  String get searchPlaceholder;

  /// No description provided for @titleFilterJobs.
  ///
  /// In es, this message translates to:
  /// **'Filtrar trabajos'**
  String get titleFilterJobs;

  /// No description provided for @filterAll.
  ///
  /// In es, this message translates to:
  /// **'Todos'**
  String get filterAll;

  /// No description provided for @emptyLogsTitle.
  ///
  /// In es, this message translates to:
  /// **'No hay trabajos registrados'**
  String get emptyLogsTitle;

  /// No description provided for @emptyLogsDescHasPlants.
  ///
  /// In es, this message translates to:
  /// **'Registra tu primer riego, abonado o poda para llevar la bitácora de tus plantas al día.'**
  String get emptyLogsDescHasPlants;

  /// No description provided for @emptyLogsDescNoPlants.
  ///
  /// In es, this message translates to:
  /// **'Primero debes registrar alguna planta para empezar a anotar trabajos sobre ella.'**
  String get emptyLogsDescNoPlants;

  /// No description provided for @dialogDeleteLogTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Eliminar trabajo?'**
  String get dialogDeleteLogTitle;

  /// No description provided for @dialogDeleteLogMessage.
  ///
  /// In es, this message translates to:
  /// **'¿Estás seguro de que deseas eliminar este registro de trabajo de {name}?'**
  String dialogDeleteLogMessage(String name);

  /// No description provided for @filterByPlant.
  ///
  /// In es, this message translates to:
  /// **'Filtrando por: {name}'**
  String filterByPlant(String name);

  /// No description provided for @emptyPlantsTitle.
  ///
  /// In es, this message translates to:
  /// **'Tu jardín está vacío'**
  String get emptyPlantsTitle;

  /// No description provided for @emptyPlantsDesc.
  ///
  /// In es, this message translates to:
  /// **'Agrega tus plantas para llevar un control estricto de sus riegos, abonos y podas.'**
  String get emptyPlantsDesc;

  /// No description provided for @dialogDeletePlantTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Eliminar planta?'**
  String get dialogDeletePlantTitle;

  /// No description provided for @dialogDeletePlantMessage.
  ///
  /// In es, this message translates to:
  /// **'¿Estás seguro de que deseas eliminar la planta \"{name}\"? Esta acción no se puede deshacer.'**
  String dialogDeletePlantMessage(String name);

  /// No description provided for @toastQuickActionSuccess.
  ///
  /// In es, this message translates to:
  /// **'¡Registrado: {task} para {plant}! 💚'**
  String toastQuickActionSuccess(String task, String plant);

  /// No description provided for @titleHomeSummary.
  ///
  /// In es, this message translates to:
  /// **'Resumen'**
  String get titleHomeSummary;

  /// No description provided for @statPlantsLabel.
  ///
  /// In es, this message translates to:
  /// **'Plantas'**
  String get statPlantsLabel;

  /// No description provided for @statWorksThisWeekLabel.
  ///
  /// In es, this message translates to:
  /// **'Trabajos esta semana'**
  String get statWorksThisWeekLabel;

  /// No description provided for @statWateringWarningsLabel.
  ///
  /// In es, this message translates to:
  /// **'Riegos pendientes'**
  String get statWateringWarningsLabel;

  /// No description provided for @plantNoType.
  ///
  /// In es, this message translates to:
  /// **'Especie no especificada'**
  String get plantNoType;

  /// No description provided for @plantNoLocation.
  ///
  /// In es, this message translates to:
  /// **'Sin ubicación'**
  String get plantNoLocation;

  /// No description provided for @plantNoWateringLogged.
  ///
  /// In es, this message translates to:
  /// **'Sin riego registrado'**
  String get plantNoWateringLogged;

  /// No description provided for @accessibilityWateringOverdue.
  ///
  /// In es, this message translates to:
  /// **'Riego atrasado respecto a la media'**
  String get accessibilityWateringOverdue;

  /// No description provided for @titleQuickRegister.
  ///
  /// In es, this message translates to:
  /// **'Registro rápido'**
  String get titleQuickRegister;

  /// No description provided for @viewDetails.
  ///
  /// In es, this message translates to:
  /// **'Ver detalles'**
  String get viewDetails;

  /// No description provided for @dateToday.
  ///
  /// In es, this message translates to:
  /// **'Hoy'**
  String get dateToday;

  /// No description provided for @dateYesterday.
  ///
  /// In es, this message translates to:
  /// **'Ayer'**
  String get dateYesterday;

  /// No description provided for @titleWorkHistory.
  ///
  /// In es, this message translates to:
  /// **'Cronología de trabajos'**
  String get titleWorkHistory;

  /// No description provided for @emptyHistoryDesc.
  ///
  /// In es, this message translates to:
  /// **'No hay trabajos registrados en la cronología de esta planta.'**
  String get emptyHistoryDesc;

  /// No description provided for @dialogDeletePhotoTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Eliminar foto?'**
  String get dialogDeletePhotoTitle;

  /// No description provided for @dialogDeletePhotoMessage.
  ///
  /// In es, this message translates to:
  /// **'¿Estás seguro de que deseas eliminar esta foto de evolución?'**
  String get dialogDeletePhotoMessage;

  /// No description provided for @titleBonsaiPhotos.
  ///
  /// In es, this message translates to:
  /// **'Fotos y Evolución'**
  String get titleBonsaiPhotos;

  /// No description provided for @emptyPhotosDesc.
  ///
  /// In es, this message translates to:
  /// **'No hay fotos de evolución registradas. Añade una para empezar a documentar visualmente el desarrollo de tu bonsái.'**
  String get emptyPhotosDesc;

  /// No description provided for @toastProfilePhotoUpdated.
  ///
  /// In es, this message translates to:
  /// **'Foto de perfil actualizada 🖼️'**
  String get toastProfilePhotoUpdated;

  /// No description provided for @setAsProfilePhoto.
  ///
  /// In es, this message translates to:
  /// **'Establecer como perfil'**
  String get setAsProfilePhoto;

  /// No description provided for @selectFromEvolutionPhotos.
  ///
  /// In es, this message translates to:
  /// **'Seleccionar de tus fotos de evolución:'**
  String get selectFromEvolutionPhotos;

  /// No description provided for @noEvolutionPhotosAvailable.
  ///
  /// In es, this message translates to:
  /// **'No hay fotos de evolución disponibles. Añade fotos de evolución para seleccionarlas como foto de perfil.'**
  String get noEvolutionPhotosAvailable;

  /// No description provided for @tabSummary.
  ///
  /// In es, this message translates to:
  /// **'Resumen'**
  String get tabSummary;

  /// No description provided for @tabChronology.
  ///
  /// In es, this message translates to:
  /// **'Cronología'**
  String get tabChronology;

  /// No description provided for @tabPhotos.
  ///
  /// In es, this message translates to:
  /// **'Fotos'**
  String get tabPhotos;

  /// No description provided for @lastWorkByType.
  ///
  /// In es, this message translates to:
  /// **'Último trabajo por categoría'**
  String get lastWorkByType;

  /// No description provided for @plantAcquiredDateLabel.
  ///
  /// In es, this message translates to:
  /// **'Fecha de obtención'**
  String get plantAcquiredDateLabel;

  /// No description provided for @plantLocationLabel.
  ///
  /// In es, this message translates to:
  /// **'Ubicación'**
  String get plantLocationLabel;

  /// No description provided for @recommendedTasksTitle.
  ///
  /// In es, this message translates to:
  /// **'Tareas Recomendadas ({month})'**
  String recommendedTasksTitle(String month);

  /// No description provided for @recommendedTasksDesc.
  ///
  /// In es, this message translates to:
  /// **'Calendario específico para {species} ({scientific}):'**
  String recommendedTasksDesc(String species, String scientific);

  /// No description provided for @recommendedTasksFallback.
  ///
  /// In es, this message translates to:
  /// **'Edita la planta y elige una especie de bonsái predefinida para ver sus tareas recomendadas de este mes.'**
  String get recommendedTasksFallback;

  /// No description provided for @noWorkRecorded.
  ///
  /// In es, this message translates to:
  /// **'Sin registros aún'**
  String get noWorkRecorded;

  /// No description provided for @quickLogTooltip.
  ///
  /// In es, this message translates to:
  /// **'Registro rápido'**
  String get quickLogTooltip;

  /// No description provided for @settingsSectionLanguage.
  ///
  /// In es, this message translates to:
  /// **'Idioma'**
  String get settingsSectionLanguage;

  /// No description provided for @settingsSectionTheme.
  ///
  /// In es, this message translates to:
  /// **'Apariencia y Tema'**
  String get settingsSectionTheme;

  /// No description provided for @settingsSectionData.
  ///
  /// In es, this message translates to:
  /// **'Gestión de Datos (Migración)'**
  String get settingsSectionData;

  /// No description provided for @settingsBtnExportFile.
  ///
  /// In es, this message translates to:
  /// **'Exportar a Archivo'**
  String get settingsBtnExportFile;

  /// No description provided for @settingsDescExportFile.
  ///
  /// In es, this message translates to:
  /// **'Guarda un archivo de copia de seguridad (con tus fotos incluidas) en tu dispositivo para transferirlo a otro móvil'**
  String get settingsDescExportFile;

  /// No description provided for @settingsBtnImportFile.
  ///
  /// In es, this message translates to:
  /// **'Importar desde Archivo'**
  String get settingsBtnImportFile;

  /// No description provided for @settingsDescImportFile.
  ///
  /// In es, this message translates to:
  /// **'Selecciona un archivo de copia de seguridad previamente exportado para recuperar tus datos'**
  String get settingsDescImportFile;

  /// No description provided for @settingsBtnClearAll.
  ///
  /// In es, this message translates to:
  /// **'Borrar Toda la Base de Datos'**
  String get settingsBtnClearAll;

  /// No description provided for @settingsDescClearAll.
  ///
  /// In es, this message translates to:
  /// **'Elimina de forma permanente todas las plantas y registros de tu teléfono'**
  String get settingsDescClearAll;

  /// No description provided for @settingsSectionContact.
  ///
  /// In es, this message translates to:
  /// **'Soporte y Contacto'**
  String get settingsSectionContact;

  /// No description provided for @settingsBtnContact.
  ///
  /// In es, this message translates to:
  /// **'Contactar por Email'**
  String get settingsBtnContact;

  /// No description provided for @settingsDescContact.
  ///
  /// In es, this message translates to:
  /// **'Envía tus comentarios o problemas a {email}'**
  String settingsDescContact(String email);

  /// No description provided for @toastExportSuccess.
  ///
  /// In es, this message translates to:
  /// **'Copia de seguridad exportada correctamente'**
  String get toastExportSuccess;

  /// No description provided for @toastErrorPrefix.
  ///
  /// In es, this message translates to:
  /// **'Error: {error}'**
  String toastErrorPrefix(String error);

  /// No description provided for @toastImportSuccess.
  ///
  /// In es, this message translates to:
  /// **'Datos importados correctamente'**
  String get toastImportSuccess;

  /// No description provided for @dialogClearConfirmTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Borrar todos los datos?'**
  String get dialogClearConfirmTitle;

  /// No description provided for @dialogClearConfirmMessage.
  ///
  /// In es, this message translates to:
  /// **'Esta acción eliminará permanentemente todas las plantas, registros y fotos. No se puede deshacer.'**
  String get dialogClearConfirmMessage;

  /// No description provided for @toastClearSuccess.
  ///
  /// In es, this message translates to:
  /// **'Todos los datos han sido eliminados'**
  String get toastClearSuccess;

  /// No description provided for @toastNoEmailClient.
  ///
  /// In es, this message translates to:
  /// **'No se encontró un cliente de correo'**
  String get toastNoEmailClient;

  /// No description provided for @exportBackupDialogTitle.
  ///
  /// In es, this message translates to:
  /// **'Exportar copia de seguridad'**
  String get exportBackupDialogTitle;

  /// No description provided for @importBackupDialogTitle.
  ///
  /// In es, this message translates to:
  /// **'Importar copia de seguridad'**
  String get importBackupDialogTitle;

  /// No description provided for @settingsLanguageTitle.
  ///
  /// In es, this message translates to:
  /// **'Idioma de la aplicación'**
  String get settingsLanguageTitle;

  /// No description provided for @settingsLanguageDesc.
  ///
  /// In es, this message translates to:
  /// **'Selecciona el idioma de la interfaz'**
  String get settingsLanguageDesc;

  /// No description provided for @langOptionSystem.
  ///
  /// In es, this message translates to:
  /// **'Sistema'**
  String get langOptionSystem;

  /// No description provided for @langOptionEs.
  ///
  /// In es, this message translates to:
  /// **'Español'**
  String get langOptionEs;

  /// No description provided for @langOptionEn.
  ///
  /// In es, this message translates to:
  /// **'English'**
  String get langOptionEn;

  /// No description provided for @langOptionFr.
  ///
  /// In es, this message translates to:
  /// **'Français'**
  String get langOptionFr;

  /// No description provided for @langOptionIt.
  ///
  /// In es, this message translates to:
  /// **'Italiano'**
  String get langOptionIt;

  /// No description provided for @settingsThemeTitle.
  ///
  /// In es, this message translates to:
  /// **'Tema de la aplicación'**
  String get settingsThemeTitle;

  /// No description provided for @settingsThemeDesc.
  ///
  /// In es, this message translates to:
  /// **'Elige la apariencia visual de la aplicación'**
  String get settingsThemeDesc;

  /// No description provided for @themeOptionSystem.
  ///
  /// In es, this message translates to:
  /// **'Sistema'**
  String get themeOptionSystem;

  /// No description provided for @themeOptionLight.
  ///
  /// In es, this message translates to:
  /// **'Claro'**
  String get themeOptionLight;

  /// No description provided for @themeOptionDark.
  ///
  /// In es, this message translates to:
  /// **'Oscuro'**
  String get themeOptionDark;

  /// No description provided for @taskTypeWatering.
  ///
  /// In es, this message translates to:
  /// **'Riego'**
  String get taskTypeWatering;

  /// No description provided for @taskTypeFertilizing.
  ///
  /// In es, this message translates to:
  /// **'Abonado'**
  String get taskTypeFertilizing;

  /// No description provided for @taskTypePruning.
  ///
  /// In es, this message translates to:
  /// **'Poda'**
  String get taskTypePruning;

  /// No description provided for @taskTypePinching.
  ///
  /// In es, this message translates to:
  /// **'Pinzado'**
  String get taskTypePinching;

  /// No description provided for @taskTypeWiring.
  ///
  /// In es, this message translates to:
  /// **'Alambrado'**
  String get taskTypeWiring;

  /// No description provided for @taskTypeDefoliation.
  ///
  /// In es, this message translates to:
  /// **'Defoliado'**
  String get taskTypeDefoliation;

  /// No description provided for @taskTypeRepotting.
  ///
  /// In es, this message translates to:
  /// **'Transplante'**
  String get taskTypeRepotting;

  /// No description provided for @taskTypeCleaning.
  ///
  /// In es, this message translates to:
  /// **'Limpieza'**
  String get taskTypeCleaning;

  /// No description provided for @taskTypeWoodwork.
  ///
  /// In es, this message translates to:
  /// **'Trabajo en madera'**
  String get taskTypeWoodwork;

  /// No description provided for @taskTypeSpraying.
  ///
  /// In es, this message translates to:
  /// **'Fumigado'**
  String get taskTypeSpraying;

  /// No description provided for @taskTypeOther.
  ///
  /// In es, this message translates to:
  /// **'Otro'**
  String get taskTypeOther;

  /// No description provided for @updateAvailableTitle.
  ///
  /// In es, this message translates to:
  /// **'Nueva versión disponible'**
  String get updateAvailableTitle;

  /// No description provided for @updateAvailableDesc.
  ///
  /// In es, this message translates to:
  /// **'BonsaiDroid {version} (build {build}) ya está publicada. Descarga el APK e instálalo encima de la app actual.'**
  String updateAvailableDesc(String version, int build);

  /// No description provided for @btnDownloadUpdate.
  ///
  /// In es, this message translates to:
  /// **'Descargar'**
  String get btnDownloadUpdate;

  /// No description provided for @btnDismissUpdate.
  ///
  /// In es, this message translates to:
  /// **'Ahora no'**
  String get btnDismissUpdate;

  /// No description provided for @settingsSectionUpdates.
  ///
  /// In es, this message translates to:
  /// **'Actualizaciones'**
  String get settingsSectionUpdates;

  /// No description provided for @settingsBtnUpdateAvailable.
  ///
  /// In es, this message translates to:
  /// **'Descargar actualización'**
  String get settingsBtnUpdateAvailable;

  /// No description provided for @settingsDescUpdateAvailable.
  ///
  /// In es, this message translates to:
  /// **'Build {build} disponible (tienes {installed})'**
  String settingsDescUpdateAvailable(int build, String installed);

  /// No description provided for @settingsBtnCheckUpdates.
  ///
  /// In es, this message translates to:
  /// **'Buscar actualizaciones'**
  String get settingsBtnCheckUpdates;

  /// No description provided for @settingsDescCheckUpdates.
  ///
  /// In es, this message translates to:
  /// **'Versión instalada: {installed}'**
  String settingsDescCheckUpdates(String installed);

  /// No description provided for @toastUpToDate.
  ///
  /// In es, this message translates to:
  /// **'Ya tienes la última versión'**
  String get toastUpToDate;

  /// No description provided for @toastUpdateCheckFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo comprobar. Revisa tu conexión a internet.'**
  String get toastUpdateCheckFailed;

  /// No description provided for @toastCannotOpenLink.
  ///
  /// In es, this message translates to:
  /// **'No se pudo abrir el enlace'**
  String get toastCannotOpenLink;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es', 'fr', 'it'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'it':
      return AppLocalizationsIt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
