// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get btnCancel => 'Cancel';

  @override
  String get btnSave => 'Save Changes';

  @override
  String get btnSavePlant => 'Save Plant';

  @override
  String get btnRegister => 'Record';

  @override
  String get btnDelete => 'Delete';

  @override
  String get btnEdit => 'Edit';

  @override
  String get btnUnderstood => 'Understood';

  @override
  String get btnRegisterWork => 'Log Work';

  @override
  String get btnAddPhoto => 'Add Photo';

  @override
  String get btnAddPlant => 'Add Plant';

  @override
  String get btnRegisterFirstJob => 'Record First Work';

  @override
  String get btnAddFirstPlant => 'Add My First Plant';

  @override
  String get btnRemoveCurrentProfilePhoto => 'Remove current profile photo';

  @override
  String get btnGallery => 'Gallery';

  @override
  String get btnCamera => 'Camera';

  @override
  String get btnDeleteAllConfirm => 'Delete all';

  @override
  String get dialogAddLogTitle => 'Record Work';

  @override
  String get dialogAddPhotoTitle => 'Add Evolution Photo';

  @override
  String get dialogAddPlantTitle => 'Add New Plant';

  @override
  String get editLogTitle => 'Edit Work Log';

  @override
  String get editPhotoTitle => 'Edit Photo';

  @override
  String get editPlantTitle => 'Edit Plant';

  @override
  String get changeProfilePhotoTitle => 'Change profile photo';

  @override
  String get speciesPickerTitle => 'Select Bonsai Species';

  @override
  String get dialogAddLogPlantsLabel => 'Select one or multiple Plants';

  @override
  String get dialogAddLogTypeLabel => 'Work Type';

  @override
  String get dialogAddLogDateLabel => 'Work Date (DD/MM/YYYY)';

  @override
  String get dialogAddLogHealthLabel => 'Plant health status';

  @override
  String get dialogAddLogNotesLabel => 'Notes / Work details';

  @override
  String get dialogAddLogNotesPlaceholder =>
      'e.g., Fertilizer added, watered generously.';

  @override
  String dialogAddLogSelectAll(int count) {
    return 'All ($count)';
  }

  @override
  String get dialogAddLogDeselectAll => 'Deselect all';

  @override
  String get photoDateLabel => 'Photo date';

  @override
  String get dialogAddPhotoNotesLabel => 'Evolution notes or work';

  @override
  String get dialogAddPhotoNotesPlaceholder => 'Write a note for this photo...';

  @override
  String get dialogAddPlantNameLabel => 'Name (e.g., Living Room Monstera)';

  @override
  String get dialogAddPlantNamePlaceholder => 'Ficus, Aloe, etc.';

  @override
  String get dialogAddPlantTypeLabel =>
      'Species/Variety (e.g., Monstera Deliciosa)';

  @override
  String get dialogAddPlantStyleLabel => 'Style (e.g., Chokkan, Moyogi)';

  @override
  String get dialogAddPlantStylePlaceholder =>
      'Formal upright, informal upright, etc.';

  @override
  String get dialogAddPlantLocationLabel =>
      'Location (e.g., Terrace, Indoor, Balcony)';

  @override
  String get dialogAddPlantAcquiredDateLabel => 'Acquisition Date (DD/MM/YYYY)';

  @override
  String get dialogAddPlantPurchaseLocationLabel =>
      'Place of purchase (e.g., Green Valley Nursery)';

  @override
  String get dialogAddPlantPriceLabel => 'Price (€)';

  @override
  String get dialogAddPlantNotesLabel => 'Initial notes (e.g., Special care)';

  @override
  String get speciesPickerSearch =>
      'Search species (e.g., Maple, Elm, Pine...)';

  @override
  String get speciesPickerEmpty => 'No species found';

  @override
  String accessibilityStarRating(int count) {
    return 'Rate $count stars';
  }

  @override
  String get accessibilityDeletePlant => 'Delete plant';

  @override
  String get accessibilityEditPlant => 'Edit plant';

  @override
  String get accessibilityViewHistory => 'View history';

  @override
  String get titleLogbook => 'Logbook';

  @override
  String get subtitleLogbook => 'Summary of completed work';

  @override
  String get titlePlants => 'My Plants';

  @override
  String get subtitlePlants => 'Collection of plants in your garden';

  @override
  String get titleSettings => 'Settings';

  @override
  String get subtitleSettings => 'Manage and backup your data';

  @override
  String get tabHome => 'Home';

  @override
  String get tabPlants => 'Plants';

  @override
  String get tabSettings => 'Settings';

  @override
  String get toastNeedPlantFirst => 'Add a plant first before recording work';

  @override
  String get searchPlaceholder => 'Search by plant or notes...';

  @override
  String get titleFilterJobs => 'Filter jobs';

  @override
  String get filterAll => 'All';

  @override
  String get emptyLogsTitle => 'No recorded work';

  @override
  String get emptyLogsDescHasPlants =>
      'Record your first watering, fertilizing, or pruning to keep your plants\' logbook up to date.';

  @override
  String get emptyLogsDescNoPlants =>
      'First you must register a plant to start recording work on it.';

  @override
  String get dialogDeleteLogTitle => 'Delete log?';

  @override
  String dialogDeleteLogMessage(String name) {
    return 'Are you sure you want to delete this work log for $name?';
  }

  @override
  String filterByPlant(String name) {
    return 'Filtering by: $name';
  }

  @override
  String get emptyPlantsTitle => 'Your garden is empty';

  @override
  String get emptyPlantsDesc =>
      'Add your plants to keep strict track of their waterings, fertilizations, and prunings.';

  @override
  String get dialogDeletePlantTitle => 'Delete plant?';

  @override
  String dialogDeletePlantMessage(String name) {
    return 'Are you sure you want to delete the plant \"$name\"? This action cannot be undone.';
  }

  @override
  String toastQuickActionSuccess(String task, String plant) {
    return 'Recorded: $task for $plant! 💚';
  }

  @override
  String get titleHomeSummary => 'Summary';

  @override
  String get statPlantsLabel => 'Plants';

  @override
  String get statWorksThisWeekLabel => 'Works this week';

  @override
  String get statWateringWarningsLabel => 'Watering due';

  @override
  String get plantNoType => 'Species not specified';

  @override
  String get plantNoLocation => 'No location';

  @override
  String get plantNoWateringLogged => 'No watering logged';

  @override
  String get accessibilityWateringOverdue =>
      'Watering overdue compared to average';

  @override
  String get titleQuickRegister => 'Quick record';

  @override
  String get viewDetails => 'View details';

  @override
  String get dateToday => 'Today';

  @override
  String get dateYesterday => 'Yesterday';

  @override
  String get titleWorkHistory => 'Work history';

  @override
  String get emptyHistoryDesc =>
      'No work logged in this plant\'s timeline yet.';

  @override
  String get dialogDeletePhotoTitle => 'Delete photo?';

  @override
  String get dialogDeletePhotoMessage =>
      'Are you sure you want to delete this evolution photo?';

  @override
  String get titleBonsaiPhotos => 'Photos and Evolution';

  @override
  String get emptyPhotosDesc =>
      'No evolution photos recorded. Add one to start visually documenting your bonsai\'s development.';

  @override
  String get toastProfilePhotoUpdated => 'Profile photo updated 🖼️';

  @override
  String get setAsProfilePhoto => 'Set as profile photo';

  @override
  String get selectFromEvolutionPhotos => 'Select from your evolution photos:';

  @override
  String get noEvolutionPhotosAvailable =>
      'No evolution photos available. Add evolution photos to select them as profile picture.';

  @override
  String get tabSummary => 'Summary';

  @override
  String get tabChronology => 'Chronology';

  @override
  String get tabPhotos => 'Photos';

  @override
  String get lastWorkByType => 'Latest work by category';

  @override
  String get plantAcquiredDateLabel => 'Acquisition Date';

  @override
  String get plantLocationLabel => 'Location';

  @override
  String recommendedTasksTitle(String month) {
    return 'Recommended Tasks ($month)';
  }

  @override
  String recommendedTasksDesc(String species, String scientific) {
    return 'Specific calendar for $species ($scientific):';
  }

  @override
  String get recommendedTasksFallback =>
      'Edit the plant and choose a predefined bonsai species to see its recommended tasks for this month.';

  @override
  String get noWorkRecorded => 'No logs yet';

  @override
  String get quickLogTooltip => 'Quick log';

  @override
  String get settingsSectionLanguage => 'Language';

  @override
  String get settingsSectionTheme => 'Appearance & Theme';

  @override
  String get settingsSectionData => 'Data Management (Migration)';

  @override
  String get settingsBtnExportFile => 'Export to File';

  @override
  String get settingsDescExportFile =>
      'Save a backup file (including your photos) on your device to transfer it to another mobile phone';

  @override
  String get settingsBtnImportFile => 'Import from File';

  @override
  String get settingsDescImportFile =>
      'Select a previously exported backup file to restore your data';

  @override
  String get settingsBtnClearAll => 'Delete Entire Database';

  @override
  String get settingsDescClearAll =>
      'Permanently delete all plants and logs from your phone';

  @override
  String get settingsSectionContact => 'Support & Contact';

  @override
  String get settingsBtnContact => 'Contact by Email';

  @override
  String settingsDescContact(String email) {
    return 'Send your feedback or issues to $email';
  }

  @override
  String get toastExportSuccess => 'Backup exported successfully';

  @override
  String toastErrorPrefix(String error) {
    return 'Error: $error';
  }

  @override
  String get toastImportSuccess => 'Data imported successfully';

  @override
  String get dialogClearConfirmTitle => 'Delete all data?';

  @override
  String get dialogClearConfirmMessage =>
      'This action will permanently delete all plants, logs, and photos. This cannot be undone.';

  @override
  String get toastClearSuccess => 'All data has been deleted';

  @override
  String get toastNoEmailClient => 'No email client found';

  @override
  String get exportBackupDialogTitle => 'Export backup';

  @override
  String get importBackupDialogTitle => 'Import backup';

  @override
  String get settingsLanguageTitle => 'App Language';

  @override
  String get settingsLanguageDesc => 'Choose application display language';

  @override
  String get langOptionSystem => 'System';

  @override
  String get langOptionEs => 'Español';

  @override
  String get langOptionEn => 'English';

  @override
  String get langOptionFr => 'Français';

  @override
  String get langOptionIt => 'Italiano';

  @override
  String get settingsThemeTitle => 'App Theme';

  @override
  String get settingsThemeDesc => 'Choose application theme appearance';

  @override
  String get themeOptionSystem => 'System';

  @override
  String get themeOptionLight => 'Light';

  @override
  String get themeOptionDark => 'Dark';

  @override
  String get taskTypeWatering => 'Watering';

  @override
  String get taskTypeFertilizing => 'Fertilizing';

  @override
  String get taskTypePruning => 'Pruning';

  @override
  String get taskTypePinching => 'Pinching';

  @override
  String get taskTypeWiring => 'Wiring';

  @override
  String get taskTypeDefoliation => 'Defoliation';

  @override
  String get taskTypeRepotting => 'Repotting';

  @override
  String get taskTypeCleaning => 'Cleaning';

  @override
  String get taskTypeWoodwork => 'Deadwood work';

  @override
  String get taskTypeSpraying => 'Spraying & Fumigation';

  @override
  String get taskTypeOther => 'Other';

  @override
  String get updateAvailableTitle => 'New version available';

  @override
  String updateAvailableDesc(String version, int build) {
    return 'BonsaiDroid $version (build $build) has been released. Download the APK and install it over the current app.';
  }

  @override
  String get btnDownloadUpdate => 'Download';

  @override
  String get btnDismissUpdate => 'Not now';

  @override
  String get settingsSectionUpdates => 'Updates';

  @override
  String get settingsBtnUpdateAvailable => 'Download update';

  @override
  String settingsDescUpdateAvailable(int build, String installed) {
    return 'Build $build available (you have $installed)';
  }

  @override
  String get settingsBtnCheckUpdates => 'Check for updates';

  @override
  String settingsDescCheckUpdates(String installed) {
    return 'Installed version: $installed';
  }

  @override
  String get toastUpToDate => 'You already have the latest version';

  @override
  String get toastUpdateCheckFailed =>
      'Couldn\'t check. Please check your internet connection.';

  @override
  String get toastCannotOpenLink => 'Couldn\'t open the link';
}
