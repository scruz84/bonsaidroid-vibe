// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get btnCancel => 'Annulla';

  @override
  String get btnSave => 'Salva Modifiche';

  @override
  String get btnSavePlant => 'Salva pianta';

  @override
  String get btnRegister => 'Registra';

  @override
  String get btnDelete => 'Elimina';

  @override
  String get btnEdit => 'Modifica';

  @override
  String get btnUnderstood => 'Ho capito';

  @override
  String get btnRegisterWork => 'Registra lavoro';

  @override
  String get btnAddPhoto => 'Aggiungi foto';

  @override
  String get btnAddPlant => 'Aggiungi pianta';

  @override
  String get btnRegisterFirstJob => 'Registra primo lavoro';

  @override
  String get btnAddFirstPlant => 'Aggiungi la mia prima pianta';

  @override
  String get btnRemoveCurrentProfilePhoto => 'Rimuovi foto profilo attuale';

  @override
  String get btnGallery => 'Galleria';

  @override
  String get btnCamera => 'Fotocamera';

  @override
  String get btnDeleteAllConfirm => 'Cancella tutto';

  @override
  String get dialogAddLogTitle => 'Registra lavoro';

  @override
  String get dialogAddPhotoTitle => 'Aggiungi foto di evoluzione';

  @override
  String get dialogAddPlantTitle => 'Aggiungi nuova pianta';

  @override
  String get editLogTitle => 'Modifica Lavoro';

  @override
  String get editPhotoTitle => 'Modifica Foto';

  @override
  String get editPlantTitle => 'Modifica Pianta';

  @override
  String get changeProfilePhotoTitle => 'Cambia foto del profilo';

  @override
  String get speciesPickerTitle => 'Seleziona specie di Bonsai';

  @override
  String get dialogAddLogPlantsLabel => 'Seleziona una o più piante';

  @override
  String get dialogAddLogTypeLabel => 'Tipo di lavoro';

  @override
  String get dialogAddLogDateLabel => 'Data del lavoro (GG/MM/AAAA)';

  @override
  String get dialogAddLogHealthLabel => 'Stato di salute della pianta';

  @override
  String get dialogAddLogNotesLabel => 'Note / Dettagli del lavoro';

  @override
  String get dialogAddLogNotesPlaceholder =>
      'es. Aggiunto concime, annaffiato abbondantemente.';

  @override
  String dialogAddLogSelectAll(int count) {
    return 'Tutte ($count)';
  }

  @override
  String get dialogAddLogDeselectAll => 'Deseleziona tutte';

  @override
  String get photoDateLabel => 'Data della foto';

  @override
  String get dialogAddPhotoNotesLabel => 'Note di evoluzione o lavori';

  @override
  String get dialogAddPhotoNotesPlaceholder =>
      'Scrivi una nota per questa foto...';

  @override
  String get dialogAddPlantNameLabel => 'Nome (es. Monstera del soggiorno)';

  @override
  String get dialogAddPlantNamePlaceholder => 'Ficus, Aloe, ecc.';

  @override
  String get dialogAddPlantTypeLabel =>
      'Specie/Varietà (es. Monstera Deliciosa)';

  @override
  String get dialogAddPlantStyleLabel => 'Stile (es. Chokkan, Moyogi)';

  @override
  String get dialogAddPlantStylePlaceholder =>
      'Eretto formale, eretto informale, ecc.';

  @override
  String get dialogAddPlantLocationLabel =>
      'Ubicazione (es. Terrazzo, Interno, Balcone)';

  @override
  String get dialogAddPlantAcquiredDateLabel =>
      'Data di acquisizione (GG/MM/AAAA)';

  @override
  String get dialogAddPlantPurchaseLocationLabel =>
      'Luogo di acquisto (es. Vivaio Il Bonsai)';

  @override
  String get dialogAddPlantPriceLabel => 'Prezzo (€)';

  @override
  String get dialogAddPlantNotesLabel => 'Note iniziali (es. Cure speciali)';

  @override
  String get speciesPickerSearch => 'Cerca specie (es. Acero, Olmo, Pino...)';

  @override
  String get speciesPickerEmpty => 'Nessuna specie trovata';

  @override
  String accessibilityStarRating(int count) {
    return 'Valuta $count stelle';
  }

  @override
  String get accessibilityDeletePlant => 'Elimina pianta';

  @override
  String get accessibilityEditPlant => 'Modifica pianta';

  @override
  String get accessibilityViewHistory => 'Visualizza cronologia';

  @override
  String get titleLogbook => 'Registro';

  @override
  String get subtitleLogbook => 'Riepilogo dei lavori eseguiti';

  @override
  String get titlePlants => 'Le mie piante';

  @override
  String get subtitlePlants => 'Collezione di piante del tuo giardino';

  @override
  String get titleSettings => 'Impostazioni';

  @override
  String get subtitleSettings => 'Gestione e backup dei tuoi dati';

  @override
  String get tabHome => 'Inizio';

  @override
  String get tabPlants => 'Piante';

  @override
  String get tabSettings => 'Impostazioni';

  @override
  String get toastNeedPlantFirst =>
      'Aggiungi prima una pianta prima di registrare un lavoro';

  @override
  String get searchPlaceholder => 'Cerca per pianta o note...';

  @override
  String get titleFilterJobs => 'Filtra lavori';

  @override
  String get filterAll => 'Tutti';

  @override
  String get emptyLogsTitle => 'Nessun lavoro registrato';

  @override
  String get emptyLogsDescHasPlants =>
      'Registra la tua prima annaffiatura, concimazione o potatura per tenere aggiornato il registro delle tue piante.';

  @override
  String get emptyLogsDescNoPlants =>
      'Devi prima registrare una pianta per iniziare ad annotare i lavori su di essa.';

  @override
  String get dialogDeleteLogTitle => 'Eliminare il lavoro?';

  @override
  String dialogDeleteLogMessage(String name) {
    return 'Sei sicuro di voler eliminare questo registro di lavoro per $name?';
  }

  @override
  String filterByPlant(String name) {
    return 'Filtraggio per: $name';
  }

  @override
  String get emptyPlantsTitle => 'Il tuo giardino è vuoto';

  @override
  String get emptyPlantsDesc =>
      'Aggiungi le tue piante per tenere un controllo rigoroso delle loro annaffiature, concimazioni e potature.';

  @override
  String get dialogDeletePlantTitle => 'Eliminare la pianta?';

  @override
  String dialogDeletePlantMessage(String name) {
    return 'Sei sicuro di voler eliminare la pianta \"$name\"? Questa azione non può essere annullata.';
  }

  @override
  String toastQuickActionSuccess(String task, String plant) {
    return 'Registrato: $task per $plant! 💚';
  }

  @override
  String get titleHomeSummary => 'Riepilogo';

  @override
  String get statPlantsLabel => 'Piante';

  @override
  String get statWorksThisWeekLabel => 'Lavori questa settimana';

  @override
  String get statWateringWarningsLabel => 'Annaffiature in sospeso';

  @override
  String get plantNoType => 'Specie non specificata';

  @override
  String get plantNoLocation => 'Nessuna ubicazione';

  @override
  String get plantNoWateringLogged => 'Nessuna annaffiatura registrata';

  @override
  String get accessibilityWateringOverdue =>
      'Annaffiatura in ritardo rispetto alla media';

  @override
  String get titleQuickRegister => 'Registrazione rapida';

  @override
  String get viewDetails => 'Vedi dettagli';

  @override
  String get dateToday => 'Oggi';

  @override
  String get dateYesterday => 'Ieri';

  @override
  String get titleWorkHistory => 'Cronologia dei lavori';

  @override
  String get emptyHistoryDesc =>
      'Nessun lavoro registrato nella cronologia di questa pianta.';

  @override
  String get dialogDeletePhotoTitle => 'Eliminare la foto?';

  @override
  String get dialogDeletePhotoMessage =>
      'Sei sicuro di voler eliminare questa foto dell\'evoluzione?';

  @override
  String get titleBonsaiPhotos => 'Foto ed evoluzione';

  @override
  String get emptyPhotosDesc =>
      'Nessuna foto di evoluzione registrata. Aggiungine una per iniziare a documentare visivamente lo sviluppo del tuo bonsai.';

  @override
  String get toastProfilePhotoUpdated => 'Foto del profilo aggiornata 🖼️';

  @override
  String get setAsProfilePhoto => 'Imposta come profilo';

  @override
  String get selectFromEvolutionPhotos =>
      'Seleziona dalle tue foto di evoluzione:';

  @override
  String get noEvolutionPhotosAvailable =>
      'Nessuna foto di evoluzione disponibile. Aggiungi foto di evoluzione per selezionarle come foto del profilo.';

  @override
  String get tabSummary => 'Riepilogo';

  @override
  String get tabChronology => 'Cronologia';

  @override
  String get tabPhotos => 'Foto';

  @override
  String get lastWorkByType => 'Ultimi lavori per categoria';

  @override
  String get plantAcquiredDateLabel => 'Data di acquisizione';

  @override
  String get plantLocationLabel => 'Posizione';

  @override
  String recommendedTasksTitle(String month) {
    return 'Compiti consigliati ($month)';
  }

  @override
  String recommendedTasksDesc(String species, String scientific) {
    return 'Calendario specifico per $species ($scientific):';
  }

  @override
  String get recommendedTasksFallback =>
      'Modifica la pianta e scegli una specie di bonsai predefinita per vedere i suoi compiti consigliati per questo mese.';

  @override
  String get noWorkRecorded => 'Nessun registro ancora';

  @override
  String get quickLogTooltip => 'Registrazione rapida';

  @override
  String get settingsSectionLanguage => 'Lingua';

  @override
  String get settingsSectionTheme => 'Aspetto e Tema';

  @override
  String get settingsSectionData => 'Gestione dati (Migrazione)';

  @override
  String get settingsBtnExportFile => 'Esporta su file';

  @override
  String get settingsDescExportFile =>
      'Salva un file di backup (con le tue foto incluse) sul tuo dispositivo per trasferirlo su un altro cellulare';

  @override
  String get settingsBtnImportFile => 'Importa da file';

  @override
  String get settingsDescImportFile =>
      'Seleziona un file di backup precedentemente esportato per ripristinare i tuoi dati';

  @override
  String get settingsBtnClearAll => 'Cancella l\'intero database';

  @override
  String get settingsDescClearAll =>
      'Elimina in modo permanente tutte le piante e i registri dal tuo telefono';

  @override
  String get settingsSectionContact => 'Supporto e Contatto';

  @override
  String get settingsBtnContact => 'Contatta via Email';

  @override
  String settingsDescContact(String email) {
    return 'Invia feedback o problemi a $email';
  }

  @override
  String get toastExportSuccess => 'Backup esportato con successo';

  @override
  String toastErrorPrefix(String error) {
    return 'Errore: $error';
  }

  @override
  String get toastImportSuccess => 'Dati importati con successo';

  @override
  String get dialogClearConfirmTitle => 'Cancellare tutti i dati?';

  @override
  String get dialogClearConfirmMessage =>
      'Questa azione eliminerà permanentemente tutte le piante, i registri e le foto. Non può essere annullata.';

  @override
  String get toastClearSuccess => 'Tutti i dati sono stati eliminati';

  @override
  String get toastNoEmailClient => 'Nessun client di posta trovato';

  @override
  String get exportBackupDialogTitle => 'Esporta backup';

  @override
  String get importBackupDialogTitle => 'Importa backup';

  @override
  String get settingsLanguageTitle => 'Lingua dell\'applicazione';

  @override
  String get settingsLanguageDesc => 'Scegli la lingua di visualizzazione';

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
  String get settingsThemeTitle => 'Tema dell\'applicazione';

  @override
  String get settingsThemeDesc => 'Scegli l\'aspetto visivo dell\'applicazione';

  @override
  String get themeOptionSystem => 'Sistema';

  @override
  String get themeOptionLight => 'Chiaro';

  @override
  String get themeOptionDark => 'Scuro';

  @override
  String get taskTypeWatering => 'Annaffiatura';

  @override
  String get taskTypeFertilizing => 'Concimazione';

  @override
  String get taskTypePruning => 'Potatura';

  @override
  String get taskTypePinching => 'Pinzatura';

  @override
  String get taskTypeWiring => 'Legatura';

  @override
  String get taskTypeDefoliation => 'Defogliazione';

  @override
  String get taskTypeRepotting => 'Rinvaso';

  @override
  String get taskTypeCleaning => 'Pulizia';

  @override
  String get taskTypeWoodwork => 'Lavoro sul legno';

  @override
  String get taskTypeSpraying => 'Trattamento & Fumigazione';

  @override
  String get taskTypeOther => 'Altro';

  @override
  String get updateAvailableTitle => 'Nuova versione disponibile';

  @override
  String updateAvailableDesc(String version, int build) {
    return 'BonsaiDroid $version (build $build) è stata pubblicata. Scarica l\'APK e installalo sopra l\'app attuale.';
  }

  @override
  String get btnDownloadUpdate => 'Scarica';

  @override
  String get btnDismissUpdate => 'Non ora';

  @override
  String get settingsSectionUpdates => 'Aggiornamenti';

  @override
  String get settingsBtnUpdateAvailable => 'Scarica l\'aggiornamento';

  @override
  String settingsDescUpdateAvailable(int build, String installed) {
    return 'Build $build disponibile (hai $installed)';
  }

  @override
  String get settingsBtnCheckUpdates => 'Cerca aggiornamenti';

  @override
  String settingsDescCheckUpdates(String installed) {
    return 'Versione installata: $installed';
  }

  @override
  String get toastUpToDate => 'Hai già l\'ultima versione';

  @override
  String get toastUpdateCheckFailed =>
      'Impossibile verificare. Controlla la connessione a internet.';

  @override
  String get toastCannotOpenLink => 'Impossibile aprire il link';
}
