import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter/widgets.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/models.dart';
import '../data/plant_database.dart';
import '../data/work_task_type.dart';
import '../services/reminder_service.dart';
import '../theme/app_theme.dart';

const _keyThemeMode = 'key_theme_mode';
const _keyLanguageMode = 'key_language_mode';
const _keyRemindersEnabled = 'key_reminders_enabled';

/// Single app-wide state owner, mirroring the native app's single
/// `PlantViewModel`: holds plants/work logs, search/filter state, and
/// persisted preferences, mediating every mutation through [PlantRepository].
class AppViewModel extends ChangeNotifier {
  AppViewModel({PlantRepository? repository})
      : _repository = repository ?? PlantRepository() {
    _init();
  }

  final PlantRepository _repository;

  bool _isLoading = true;
  bool get isLoading => _isLoading;

  List<Plant> _plants = [];
  List<Plant> get plants => _plants;

  List<PlantWorkLog> _workLogs = [];
  List<PlantWorkLog> get workLogs => _workLogs;

  String _searchQuery = '';
  String get searchQuery => _searchQuery;

  WorkTaskType? _filterTaskType;
  WorkTaskType? get filterTaskType => _filterTaskType;

  int? _filterPlantId;
  int? get filterPlantId => _filterPlantId;

  ThemeModeSetting _themeMode = ThemeModeSetting.system;
  ThemeModeSetting get themeMode => _themeMode;

  LanguageModeSetting _languageMode = LanguageModeSetting.system;
  LanguageModeSetting get languageMode => _languageMode;

  /// `null` when following the system locale, so `MaterialApp.locale` falls
  /// back to its own device-locale resolution within `supportedLocales`.
  Locale? get resolvedLocale => switch (_languageMode) {
        LanguageModeSetting.system => null,
        LanguageModeSetting.es => const Locale('es'),
        LanguageModeSetting.en => const Locale('en'),
        LanguageModeSetting.fr => const Locale('fr'),
        LanguageModeSetting.it => const Locale('it'),
      };

  /// Whether local care-reminder notifications are on. Defaults to **off**
  /// — there's no first-run prompt; it's a plain Settings
  /// toggle the user opts into, gated on the OS notification permission
  /// (see [setRemindersEnabled]).
  bool _remindersEnabled = false;
  bool get remindersEnabled => _remindersEnabled;

  /// Mirrors `PlantViewModel.kt`'s `combine(allWorkLogs, searchQuery,
  /// filterTaskType, filterPlantId)` — all three conditions AND together.
  List<PlantWorkLog> get filteredWorkLogs {
    final query = _searchQuery.trim().toLowerCase();
    return _workLogs.where((log) {
      final matchesQuery = query.isEmpty ||
          log.plantName.toLowerCase().contains(query) ||
          log.notes.toLowerCase().contains(query) ||
          log.taskType.toLowerCase().contains(query);
      final matchesTask = _filterTaskType == null ||
          WorkTaskType.fromString(log.taskType) == _filterTaskType;
      final matchesPlant =
          _filterPlantId == null || log.plantId == _filterPlantId;
      return matchesQuery && matchesTask && matchesPlant;
    }).toList();
  }

  Future<void> _init() async {
    final prefs = await SharedPreferences.getInstance();
    _themeMode = _parseThemeMode(prefs.getString(_keyThemeMode));
    _languageMode = _parseLanguageMode(prefs.getString(_keyLanguageMode));
    _remindersEnabled = prefs.getBool(_keyRemindersEnabled) ?? false;
    await _reload();
    _isLoading = false;
    notifyListeners();
    // Re-syncs the scheduled notifications with whatever changed while the
    // app was closed (a recommended month rolling over, the device date
    // changing) — a no-op when reminders are off.
    unawaited(_rescheduleReminders());
  }

  ThemeModeSetting _parseThemeMode(String? raw) {
    switch (raw) {
      case 'light':
        return ThemeModeSetting.light;
      case 'dark':
        return ThemeModeSetting.dark;
      default:
        return ThemeModeSetting.system;
    }
  }

  LanguageModeSetting _parseLanguageMode(String? raw) {
    switch (raw) {
      case 'es':
        return LanguageModeSetting.es;
      case 'en':
        return LanguageModeSetting.en;
      case 'fr':
        return LanguageModeSetting.fr;
      case 'it':
        return LanguageModeSetting.it;
      default:
        return LanguageModeSetting.system;
    }
  }

  Future<void> _reload() async {
    _plants = await _repository.getAllPlants();
    _workLogs = await _repository.getAllWorkLogs();
  }

  Future<void> _refreshAndNotify() async {
    await _reload();
    notifyListeners();
    // Any plant/work-log mutation can change what's due (a task just got
    // logged, a plant/species changed, a plant was deleted) — a no-op when
    // reminders are off.
    unawaited(_rescheduleReminders());
  }

  /// Recomputes the scheduled reminder notifications from the current
  /// plants/work logs. Safe to call anytime — no-ops entirely when
  /// [remindersEnabled] is false, and [ReminderService] itself swallows any
  /// platform-channel failure, so this never throws.
  Future<void> _rescheduleReminders() async {
    if (!_remindersEnabled) return;
    await ReminderService.instance.rescheduleAll(
      plants: _plants,
      workLogs: _workLogs,
      preferredLocale: resolvedLocale,
    );
  }

  void setSearchQuery(String value) {
    _searchQuery = value;
    notifyListeners();
  }

  /// Tapping the already-selected chip clears the filter, matching the
  /// native toggle-off behavior.
  void setFilterTaskType(WorkTaskType? value) {
    _filterTaskType = _filterTaskType == value ? null : value;
    notifyListeners();
  }

  void setFilterPlantId(int? value) {
    _filterPlantId = value;
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeModeSetting mode) async {
    _themeMode = mode;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyThemeMode, mode.name);
  }

  Future<void> setLanguageMode(LanguageModeSetting mode) async {
    _languageMode = mode;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyLanguageMode, mode.name);
    // Scheduled notification text is localized at schedule time, not read
    // live — re-schedule so it matches the newly-picked language.
    unawaited(_rescheduleReminders());
  }

  /// Turns local care-reminder notifications on or off. Turning on requests
  /// the OS notification permission first (see `DEVELOPMENT_RULES.md`-style
  /// opt-in gating — no code path here may schedule anything before the
  /// user has explicitly asked for it); if that's denied, the preference is
  /// left unchanged and `false` is returned so the caller (Settings) can
  /// tell the user. Turning off cancels every already-scheduled reminder.
  Future<bool> setRemindersEnabled(bool enabled) async {
    if (enabled) {
      final granted = await ReminderService.instance.requestPermission();
      if (!granted) return false;
    }
    _remindersEnabled = enabled;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyRemindersEnabled, enabled);
    if (enabled) {
      await _rescheduleReminders();
    } else {
      await ReminderService.instance.cancelAll();
    }
    return true;
  }

  // --- Plants ---

  Future<void> addPlant({
    required String name,
    String type = '',
    String location = '',
    String emoji = '🪴',
    required int acquiredDate,
    String notes = '',
    String style = '',
    double? price,
    String purchaseLocation = '',
    bool remindersEnabled = true,
  }) async {
    await _repository.insertPlant(Plant(
      name: name.trim(),
      type: type.trim(),
      location: location.trim(),
      emoji: emoji.isEmpty ? '🪴' : emoji,
      acquiredDate: acquiredDate,
      notes: notes.trim(),
      style: style.trim(),
      price: price,
      purchaseLocation: purchaseLocation.trim(),
      remindersEnabled: remindersEnabled,
    ));
    await _refreshAndNotify();
  }

  Future<void> updatePlant(Plant plant) async {
    await _repository.updatePlant(plant);
    await _refreshAndNotify();
  }

  /// Directly constructs the updated [Plant] rather than using [Plant.copyWith]
  /// — `copyWith` falls back to the old value on a null argument, which would
  /// make it impossible to ever clear the profile photo.
  Future<void> updatePlantProfilePhoto(int plantId, String? imageUri) async {
    final current = await _repository.getPlantById(plantId);
    if (current == null) return;
    await _repository.updatePlant(Plant(
      id: current.id,
      name: current.name,
      type: current.type,
      location: current.location,
      emoji: current.emoji,
      addedDate: current.addedDate,
      acquiredDate: current.acquiredDate,
      profileImageUri: imageUri,
      notes: current.notes,
      // Preserves every other field explicitly (rather than relying on
      // Plant()'s own defaults) — this constructor previously dropped
      // style/price/purchaseLocation back to their defaults on every
      // profile-photo change; fixed here alongside adding remindersEnabled
      // so the same bug doesn't reappear for the new field too.
      style: current.style,
      price: current.price,
      purchaseLocation: current.purchaseLocation,
      remindersEnabled: current.remindersEnabled,
    ));
    await _refreshAndNotify();
  }

  Future<void> deletePlant(int id) async {
    await _repository.deletePlant(id);
    if (_filterPlantId == id) _filterPlantId = null;
    await _refreshAndNotify();
  }

  // --- Work logs ---

  Future<void> addWorkLog({
    required int plantId,
    required String plantName,
    required String taskType,
    String notes = '',
    int rating = 5,
    int? workDate,
  }) async {
    await _repository.insertWorkLog(PlantWorkLog(
      plantId: plantId,
      plantName: plantName,
      taskType: taskType,
      workDate: workDate,
      notes: notes.trim(),
      rating: rating,
    ));
    await _refreshAndNotify();
  }

  Future<void> addWorkLogsForPlants({
    required List<Plant> plants,
    required String taskType,
    String notes = '',
    int rating = 5,
    int? workDate,
  }) async {
    for (final plant in plants) {
      await _repository.insertWorkLog(PlantWorkLog(
        plantId: plant.id,
        plantName: plant.name,
        taskType: taskType,
        workDate: workDate,
        notes: notes.trim(),
        rating: rating,
      ));
    }
    await _refreshAndNotify();
  }

  Future<void> updateWorkLog(PlantWorkLog log) async {
    await _repository.updateWorkLog(log);
    await _refreshAndNotify();
  }

  Future<void> deleteWorkLog(int id) async {
    await _repository.deleteWorkLog(id);
    await _refreshAndNotify();
  }

  // --- Photos ---

  Future<List<PlantPhoto>> getPhotosForPlant(int plantId) {
    return _repository.getPhotosByPlant(plantId);
  }

  Future<void> addPlantPhoto({
    required int plantId,
    required String imageUri,
    String notes = '',
    int? addedDate,
  }) async {
    final storedUri = await _persistImageIfNeeded(imageUri);
    await _repository.insertPlantPhoto(PlantPhoto(
      plantId: plantId,
      imageUri: storedUri,
      notes: notes.trim(),
      addedDate: addedDate,
    ));
    notifyListeners();
  }

  Future<void> updatePlantPhoto(PlantPhoto photo) async {
    await _repository.updatePlantPhoto(photo);
    notifyListeners();
  }

  Future<void> deletePlantPhoto(int id) async {
    await _repository.deletePlantPhoto(id);
    notifyListeners();
  }

  // --- Photo file storage ---

  int _photoFileCounter = 0;

  /// App-owned, persistent directory evolution/profile photos are copied
  /// into — never the transient cache path `image_picker` hands back, which
  /// the OS can purge and which a backup can't meaningfully reference on
  /// restore.
  Future<Directory> _photosDirectory() async {
    final docsDir = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(docsDir.path, 'photos'));
    await dir.create(recursive: true);
    return dir;
  }

  /// Copies a freshly-picked image into [_photosDirectory] under a unique
  /// filename and returns the new stable path. Bundled `assets/...` presets
  /// are returned unchanged, and a source file that can't be read (e.g. a
  /// placeholder path in a test) is also returned unchanged rather than
  /// throwing, so callers never lose the reference outright.
  Future<String> _persistImageIfNeeded(String uri) async {
    if (uri.startsWith('assets/')) return uri;
    final source = File(uri);
    if (!await source.exists()) return uri;
    try {
      final dir = await _photosDirectory();
      final filename =
          '${DateTime.now().microsecondsSinceEpoch}_${_photoFileCounter++}${p.extension(uri)}';
      final destPath = p.join(dir.path, filename);
      await source.copy(destPath);
      return destPath;
    } catch (_) {
      return uri;
    }
  }

  // --- Backup ---

  Future<void> clearAllData() async {
    await _repository.clearAllData();
    _filterPlantId = null;
    _filterTaskType = null;
    await _refreshAndNotify();
  }

  /// Builds a zip archive containing `manifest.json` (plants, work logs, and
  /// evolution photo rows) plus a `photos/` folder with the actual image
  /// bytes for every non-preset photo still present on disk — a plain-JSON
  /// export can't carry image bytes, which previously meant every photo
  /// silently vanished on restore.
  Future<Uint8List> exportBackup() async {
    final archive = Archive();
    final photoRefs = <String, String>{}; // source path -> archive entry name
    var counter = 0;

    Future<String?> registerPhoto(String? uri) async {
      if (uri == null) return null;
      if (uri.startsWith('assets/')) return uri;
      final existingRef = photoRefs[uri];
      if (existingRef != null) return existingRef;
      final file = File(uri);
      if (!await file.exists()) return uri; // dangling: keep metadata as-is
      final bytes = await file.readAsBytes();
      final entryName = 'photos/${counter++}_${p.basename(uri)}';
      photoRefs[uri] = entryName;
      archive.addFile(ArchiveFile(entryName, bytes.length, bytes));
      return entryName;
    }

    final plantsJson = <Map<String, dynamic>>[];
    for (final plant in _plants) {
      final json = plant.toJson();
      final ref = await registerPhoto(plant.profileImageUri);
      if (ref != null) {
        json['profileImageUri'] = ref;
      } else {
        json.remove('profileImageUri');
      }
      plantsJson.add(json);
    }

    final photos = await _repository.getAllPlantPhotos();
    final photosJson = <Map<String, dynamic>>[];
    for (final photo in photos) {
      final json = photo.toJson();
      json['imageUri'] = await registerPhoto(photo.imageUri) ?? photo.imageUri;
      photosJson.add(json);
    }

    final manifest = {
      'version': 2,
      'plants': plantsJson,
      'work_logs': _workLogs.map((l) => l.toJson()).toList(),
      'plant_photos': photosJson,
    };
    final manifestBytes =
        utf8.encode(const JsonEncoder.withIndent('  ').convert(manifest));
    archive.addFile(
        ArchiveFile('manifest.json', manifestBytes.length, manifestBytes));

    final zipBytes = ZipEncoder().encode(archive);
    return Uint8List.fromList(zipBytes);
  }

  Future<void> importBackup(Uint8List zipBytes) async {
    final archive = ZipDecoder().decodeBytes(zipBytes);
    final manifestFile = archive.findFile('manifest.json');
    if (manifestFile == null) {
      throw const FormatException('Missing manifest.json in backup file');
    }
    final root = jsonDecode(utf8.decode(manifestFile.content as List<int>))
        as Map<String, dynamic>;
    final plantsJson = root['plants'] as List<dynamic>;
    final logsJson = root['work_logs'] as List<dynamic>;
    final photosJson = root['plant_photos'] as List<dynamic>? ?? [];

    final resolvedRefs = <String, String>{}; // archive entry name -> new path
    Directory? photosDir;
    var counter = 0;

    Future<String?> resolvePhoto(String? ref) async {
      if (ref == null) return null;
      if (ref.startsWith('assets/')) return ref;
      final existing = resolvedRefs[ref];
      if (existing != null) return existing;
      final entry = archive.findFile(ref);
      if (entry == null) return ref; // dangling: keep metadata as-is
      photosDir ??= await _photosDirectory();
      final filename =
          '${DateTime.now().microsecondsSinceEpoch}_${counter++}${p.extension(ref)}';
      final destPath = p.join(photosDir!.path, filename);
      await File(destPath).writeAsBytes(entry.content as List<int>);
      resolvedRefs[ref] = destPath;
      return destPath;
    }

    final plantIdMap = <int, int>{};
    for (final rawPlant in plantsJson) {
      final plant = Plant.fromJson(rawPlant as Map<String, dynamic>);
      final newId = await _repository.insertPlant(Plant(
        name: plant.name,
        type: plant.type,
        location: plant.location,
        emoji: plant.emoji,
        addedDate: plant.addedDate,
        acquiredDate: plant.acquiredDate,
        profileImageUri: await resolvePhoto(plant.profileImageUri),
        notes: plant.notes,
        // Previously dropped on import (defaulted back to '' / null / true)
        // — fixed alongside adding remindersEnabled below, same bug as
        // updatePlantProfilePhoto's constructor above.
        style: plant.style,
        price: plant.price,
        purchaseLocation: plant.purchaseLocation,
        remindersEnabled: plant.remindersEnabled,
      ));
      plantIdMap[plant.id] = newId;
    }

    for (final rawLog in logsJson) {
      final log = PlantWorkLog.fromJson(rawLog as Map<String, dynamic>);
      final newPlantId = plantIdMap[log.plantId] ?? log.plantId;
      await _repository.insertWorkLog(PlantWorkLog(
        plantId: newPlantId,
        plantName: log.plantName,
        taskType: log.taskType,
        workDate: log.workDate,
        notes: log.notes,
        rating: log.rating,
      ));
    }

    for (final rawPhoto in photosJson) {
      final photo = PlantPhoto.fromJson(rawPhoto as Map<String, dynamic>);
      final newPlantId = plantIdMap[photo.plantId] ?? photo.plantId;
      final newUri = await resolvePhoto(photo.imageUri);
      if (newUri == null) continue;
      await _repository.insertPlantPhoto(PlantPhoto(
        plantId: newPlantId,
        imageUri: newUri,
        notes: photo.notes,
        addedDate: photo.addedDate,
      ));
    }

    await _refreshAndNotify();
  }
}
