// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get btnCancel => 'Annuler';

  @override
  String get btnSave => 'Enregistrer les modifications';

  @override
  String get btnSavePlant => 'Enregistrer la plante';

  @override
  String get btnRegister => 'Enregistrer';

  @override
  String get btnDelete => 'Supprimer';

  @override
  String get btnEdit => 'Modifier';

  @override
  String get btnUnderstood => 'Compris';

  @override
  String get btnRegisterWork => 'Enregistrer un travail';

  @override
  String get btnAddPhoto => 'Ajouter une photo';

  @override
  String get btnAddPlant => 'Ajouter une plante';

  @override
  String get btnRegisterFirstJob => 'Enregistrer le premier travail';

  @override
  String get btnAddFirstPlant => 'Ajouter ma première plante';

  @override
  String get btnRemoveCurrentProfilePhoto =>
      'Supprimer la photo de profil actuelle';

  @override
  String get btnGallery => 'Galerie';

  @override
  String get btnCamera => 'Appareil photo';

  @override
  String get btnDeleteAllConfirm => 'Tout effacer';

  @override
  String get dialogAddLogTitle => 'Enregistrer un travail';

  @override
  String get dialogAddPhotoTitle => 'Ajouter une photo d\'évolution';

  @override
  String get dialogAddPlantTitle => 'Ajouter une nouvelle plante';

  @override
  String get editLogTitle => 'Modifier le travail';

  @override
  String get editPhotoTitle => 'Modifier la photo';

  @override
  String get editPlantTitle => 'Modifier la plante';

  @override
  String get changeProfilePhotoTitle => 'Changer la photo de profil';

  @override
  String get speciesPickerTitle => 'Sélectionner l\'espèce de Bonsaï';

  @override
  String get dialogAddLogPlantsLabel => 'Sélectionnez une ou plusieurs plantes';

  @override
  String get dialogAddLogTypeLabel => 'Type de travail';

  @override
  String get dialogAddLogDateLabel => 'Date du travail (JJ/MM/AAAA)';

  @override
  String get dialogAddLogHealthLabel => 'État de santé de la plante';

  @override
  String get dialogAddLogNotesLabel => 'Notes / Détails du travail';

  @override
  String get dialogAddLogNotesPlaceholder =>
      'ex. Ajout d\'engrais, arrosage abondant.';

  @override
  String dialogAddLogSelectAll(int count) {
    return 'Toutes ($count)';
  }

  @override
  String get dialogAddLogDeselectAll => 'Tout désélectionner';

  @override
  String get photoDateLabel => 'Date de la photo';

  @override
  String get dialogAddPhotoNotesLabel => 'Notes d\'évolution ou travaux';

  @override
  String get dialogAddPhotoNotesPlaceholder =>
      'Écrivez une note pour cette photo...';

  @override
  String get dialogAddPlantNameLabel => 'Nom (ex. Monstera du salon)';

  @override
  String get dialogAddPlantNamePlaceholder => 'Ficus, Aloe, etc.';

  @override
  String get dialogAddPlantTypeLabel =>
      'Espèce/Variété (ex. Monstera Deliciosa)';

  @override
  String get dialogAddPlantStyleLabel => 'Style (ex. Chokkan, Moyogi)';

  @override
  String get dialogAddPlantStylePlaceholder =>
      'Droit formel, droit informel, etc.';

  @override
  String get dialogAddPlantLocationLabel =>
      'Emplacement (ex. Terrasse, Intérieur, Balcon)';

  @override
  String get dialogAddPlantAcquiredDateLabel =>
      'Date d\'obtention (JJ/MM/AAAA)';

  @override
  String get dialogAddPlantPurchaseLocationLabel =>
      'Lieu d\'achat (ex. Pépinière Le Bonsaï)';

  @override
  String get dialogAddPlantPriceLabel => 'Prix (€)';

  @override
  String get dialogAddPlantNotesLabel =>
      'Notes initiales (ex. Soins particuliers)';

  @override
  String get speciesPickerSearch =>
      'Rechercher une espèce (ex. Érable, Orme, Pin...)';

  @override
  String get speciesPickerEmpty => 'Aucune espèce trouvée';

  @override
  String accessibilityStarRating(int count) {
    return 'Noter $count étoiles';
  }

  @override
  String get accessibilityDeletePlant => 'Supprimer la plante';

  @override
  String get accessibilityEditPlant => 'Modifier la plante';

  @override
  String get accessibilityViewHistory => 'Voir l\'historique';

  @override
  String get titleLogbook => 'Carnet';

  @override
  String get subtitleLogbook => 'Résumé des travaux réalisés';

  @override
  String get titlePlants => 'Mes Plantes';

  @override
  String get subtitlePlants => 'Collection de plantes de votre jardin';

  @override
  String get titleSettings => 'Paramètres';

  @override
  String get subtitleSettings => 'Gestion et sauvegarde de vos données';

  @override
  String get tabHome => 'Accueil';

  @override
  String get tabPlants => 'Plantes';

  @override
  String get tabSettings => 'Paramètres';

  @override
  String get toastNeedPlantFirst =>
      'Ajoutez d\'abord une plante avant d\'enregistrer un travail';

  @override
  String get searchPlaceholder => 'Rechercher par plante ou notes...';

  @override
  String get titleFilterJobs => 'Filtrer les travaux';

  @override
  String get filterAll => 'Tous';

  @override
  String get emptyLogsTitle => 'Aucun travail enregistré';

  @override
  String get emptyLogsDescHasPlants =>
      'Enregistrez votre premier arrosage, engrais ou taille pour tenir le carnet de vos plantes à jour.';

  @override
  String get emptyLogsDescNoPlants =>
      'Vous devez d\'abord enregistrer une plante pour commencer à y noter des travaux.';

  @override
  String get dialogDeleteLogTitle => 'Supprimer le travail ?';

  @override
  String dialogDeleteLogMessage(String name) {
    return 'Êtes-vous sûr de vouloir supprimer cet enregistrement de travail pour $name ?';
  }

  @override
  String filterByPlant(String name) {
    return 'Filtrage par : $name';
  }

  @override
  String get emptyPlantsTitle => 'Votre jardin est vide';

  @override
  String get emptyPlantsDesc =>
      'Ajoutez vos plantes pour assurer un suivi rigoureux de leurs arrosages, engrais et tailles.';

  @override
  String get dialogDeletePlantTitle => 'Supprimer la plante ?';

  @override
  String dialogDeletePlantMessage(String name) {
    return 'Êtes-vous sûr de vouloir supprimer la plante « $name » ? Cette action est irréversible.';
  }

  @override
  String toastQuickActionSuccess(String task, String plant) {
    return 'Enregistré : $task pour $plant ! 💚';
  }

  @override
  String get titleHomeSummary => 'Résumé';

  @override
  String get statPlantsLabel => 'Plantes';

  @override
  String get statWorksThisWeekLabel => 'Travaux cette semaine';

  @override
  String get statWateringWarningsLabel => 'Arrosages en attente';

  @override
  String get plantNoType => 'Espèce non spécifiée';

  @override
  String get plantNoLocation => 'Aucun emplacement';

  @override
  String get plantNoWateringLogged => 'Aucun arrosage enregistré';

  @override
  String get accessibilityWateringOverdue =>
      'Arrosage en retard par rapport à la moyenne';

  @override
  String get titleQuickRegister => 'Enregistrement rapide';

  @override
  String get viewDetails => 'Voir les détails';

  @override
  String get dateToday => 'Aujourd\'hui';

  @override
  String get dateYesterday => 'Hier';

  @override
  String get titleWorkHistory => 'Chronologie des travaux';

  @override
  String get emptyHistoryDesc =>
      'Aucun travail enregistré dans la chronologie de cette plante.';

  @override
  String get dialogDeletePhotoTitle => 'Supprimer la photo ?';

  @override
  String get dialogDeletePhotoMessage =>
      'Êtes-vous sûr de vouloir supprimer cette photo d\'évolution ?';

  @override
  String get titleBonsaiPhotos => 'Photos et Évolution';

  @override
  String get emptyPhotosDesc =>
      'Aucune photo d\'évolution enregistrée. Ajoutez-en une pour commencer à documenter visuellement le développement de votre bonsaï.';

  @override
  String get toastProfilePhotoUpdated => 'Photo de profil mise à jour 🖼️';

  @override
  String get setAsProfilePhoto => 'Définir comme photo de profil';

  @override
  String get selectFromEvolutionPhotos =>
      'Sélectionner parmi vos photos d\'évolution :';

  @override
  String get noEvolutionPhotosAvailable =>
      'Aucune photo d\'évolution disponible. Ajoutez des photos d\'évolution pour les sélectionner comme photo de profil.';

  @override
  String get tabSummary => 'Aperçu';

  @override
  String get tabChronology => 'Chronologie';

  @override
  String get tabPhotos => 'Photos';

  @override
  String get lastWorkByType => 'Derniers travaux par catégorie';

  @override
  String get plantAcquiredDateLabel => 'Date d\'obtention';

  @override
  String get plantLocationLabel => 'Emplacement';

  @override
  String recommendedTasksTitle(String month) {
    return 'Tâches recommandées ($month)';
  }

  @override
  String recommendedTasksDesc(String species, String scientific) {
    return 'Calendrier spécifique pour $species ($scientific) :';
  }

  @override
  String get recommendedTasksFallback =>
      'Modifiez la plante et choisissez une espèce de bonsaï prédéfinie pour voir ses tâches recommandées pour ce mois.';

  @override
  String get noWorkRecorded => 'Aucun enregistrement';

  @override
  String get quickLogTooltip => 'Enregistrement rapide';

  @override
  String get settingsSectionLanguage => 'Langue';

  @override
  String get settingsSectionTheme => 'Apparence et Thème';

  @override
  String get settingsSectionData => 'Gestion des données (Migration)';

  @override
  String get settingsBtnExportFile => 'Exporter vers un fichier';

  @override
  String get settingsDescExportFile =>
      'Enregistrez un fichier de sauvegarde (avec vos photos) sur votre appareil pour le transférer vers un autre mobile';

  @override
  String get settingsBtnImportFile => 'Importer depuis un fichier';

  @override
  String get settingsDescImportFile =>
      'Sélectionnez un fichier de sauvegarde précédemment exporté pour récupérer vos données';

  @override
  String get settingsBtnClearAll => 'Effacer toute la base de données';

  @override
  String get settingsDescClearAll =>
      'Supprimez définitivement toutes les plantes et enregistrements de votre téléphone';

  @override
  String get settingsSectionContact => 'Support et contact';

  @override
  String get settingsBtnContact => 'Contacter par e-mail';

  @override
  String settingsDescContact(String email) {
    return 'Envoyez vos commentaires ou problèmes à $email';
  }

  @override
  String get toastExportSuccess => 'Sauvegarde exportée avec succès';

  @override
  String toastErrorPrefix(String error) {
    return 'Erreur : $error';
  }

  @override
  String get toastImportSuccess => 'Données importées avec succès';

  @override
  String get dialogClearConfirmTitle => 'Effacer toutes les données ?';

  @override
  String get dialogClearConfirmMessage =>
      'Cette action supprimera définitivement toutes les plantes, enregistrements et photos. Cette action est irréversible.';

  @override
  String get toastClearSuccess => 'Toutes les données ont été supprimées';

  @override
  String get toastNoEmailClient => 'Aucun client de messagerie trouvé';

  @override
  String get exportBackupDialogTitle => 'Exporter la sauvegarde';

  @override
  String get importBackupDialogTitle => 'Importer la sauvegarde';

  @override
  String get settingsLanguageTitle => 'Langue de l\'application';

  @override
  String get settingsLanguageDesc => 'Choisissez la langue d\'affichage';

  @override
  String get langOptionSystem => 'Système';

  @override
  String get langOptionEs => 'Español';

  @override
  String get langOptionEn => 'English';

  @override
  String get langOptionFr => 'Français';

  @override
  String get langOptionIt => 'Italiano';

  @override
  String get settingsThemeTitle => 'Thème de l\'application';

  @override
  String get settingsThemeDesc =>
      'Choisissez l\'apparence visuelle de l\'application';

  @override
  String get themeOptionSystem => 'Système';

  @override
  String get themeOptionLight => 'Clair';

  @override
  String get themeOptionDark => 'Sombre';

  @override
  String get taskTypeWatering => 'Arrosage';

  @override
  String get taskTypeFertilizing => 'Engrais';

  @override
  String get taskTypePruning => 'Taille';

  @override
  String get taskTypePinching => 'Pincement';

  @override
  String get taskTypeWiring => 'Ligature';

  @override
  String get taskTypeDefoliation => 'Défoliation';

  @override
  String get taskTypeRepotting => 'Rempotage';

  @override
  String get taskTypeCleaning => 'Nettoyage';

  @override
  String get taskTypeWoodwork => 'Travail du bois';

  @override
  String get taskTypeSpraying => 'Traitement & Pulvérisation';

  @override
  String get taskTypeOther => 'Autre';

  @override
  String get updateAvailableTitle => 'Nouvelle version disponible';

  @override
  String updateAvailableDesc(String version, int build) {
    return 'BonsaiDroid $version (build $build) est publiée. Téléchargez l\'APK et installez-le par-dessus l\'application actuelle.';
  }

  @override
  String get btnDownloadUpdate => 'Télécharger';

  @override
  String get btnDismissUpdate => 'Plus tard';

  @override
  String get settingsSectionUpdates => 'Mises à jour';

  @override
  String get settingsBtnUpdateAvailable => 'Télécharger la mise à jour';

  @override
  String settingsDescUpdateAvailable(int build, String installed) {
    return 'Build $build disponible (vous avez $installed)';
  }

  @override
  String get settingsBtnCheckUpdates => 'Rechercher des mises à jour';

  @override
  String settingsDescCheckUpdates(String installed) {
    return 'Version installée : $installed';
  }

  @override
  String get toastUpToDate => 'Vous avez déjà la dernière version';

  @override
  String get toastUpdateCheckFailed =>
      'Vérification impossible. Vérifiez votre connexion internet.';

  @override
  String get toastCannotOpenLink => 'Impossible d\'ouvrir le lien';
}
