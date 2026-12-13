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
import '../data/update_checker.dart';
import '../data/work_task_type.dart';
import '../theme/app_theme.dart';

const _keyThemeMode = 'key_theme_mode';
const _keyLanguageMode = 'key_language_mode';
const _keyUpdateLastCheck = 'key_update_last_check';
const _keyUpdateLatestBuild = 'key_update_latest_build';
const _keyUpdateLatestVersion = 'key_update_latest_version';
const _keyUpdateLatestUrl = 'key_update_latest_url';
const _keyUpdateDismissedBuild = 'key_update_dismissed_build';

/// Minimum time between two automatic update checks against GitHub.
const kUpdateCheckInterval = Duration(hours: 24);

/// Single app-wide state owner, mirroring the native app's single
/// `PlantViewModel`: holds plants/work logs, search/filter state, and
/// persisted preferences, mediating every mutation through [PlantRepository].
class AppViewModel extends ChangeNotifier {
  AppViewModel({PlantRepository? repository, UpdateChecker? updateChecker})
      : _repository = repository ?? PlantRepository(),
        _updateChecker = updateChecker ?? const UpdateChecker() {
    _init();
  }

  final PlantRepository _repository;
  final UpdateChecker _updateChecker;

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

  /// Whether this platform looks for new GitHub Releases (Android only).
  bool get updateCheckSupported => _updateChecker.isSupported;

  /// e.g. `1.0.0 (build 111)`, once read from the platform.
  String? _installedVersionLabel;
  String? get installedVersionLabel => _installedVersionLabel;

  int? _installedBuild;

  /// Newest release when it's newer than the installed build, else `null`.
  LatestRelease? _availableUpdate;
  LatestRelease? get availableUpdate => _availableUpdate;

  /// Whether the user hid the home-screen notice for [availableUpdate]
  /// (it stays listed in Settings).
  bool _updateNoticeDismissed = false;
  bool get showUpdateNotice => _availableUpdate != null && !_updateNoticeDismissed;

  bool _isCheckingForUpdates = false;
  bool get isCheckingForUpdates => _isCheckingForUpdates;

  /// `null` when following the system locale, so `MaterialApp.locale` falls
  /// back to its own device-locale resolution within `supportedLocales`.
  Locale? get resolvedLocale => switch (_languageMode) {
        LanguageModeSetting.system => null,
        LanguageModeSetting.es => const Locale('es'),
        LanguageModeSetting.en => const Locale('en'),
        LanguageModeSetting.fr => const Locale('fr'),
        LanguageModeSetting.it => const Locale('it'),
      };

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
    await _reload();
    _isLoading = false;
    notifyListeners();
    unawaited(checkForUpdates());
  }

  /// Looks for a newer GitHub Release than the installed build. Runs at most
  /// once per [kUpdateCheckInterval] unless [force] is set (manual check from
  /// Settings); the last result is cached so the notice also shows offline.
  /// Never throws: without network it simply finds nothing.
  ///
  /// Returns whether the check reached GitHub (always `true` when skipped
  /// because a recent check is still fresh).
  Future<bool> checkForUpdates({bool force = false}) async {
    if (!_updateChecker.isSupported || _isCheckingForUpdates) return true;
    _isCheckingForUpdates = true;
    if (force) notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      _installedBuild ??= await _updateChecker.installedBuildNumber();
      _installedVersionLabel ??= await _updateChecker.installedVersionLabel();
      _applyCachedRelease(prefs);
      notifyListeners();

      final now = DateTime.now().millisecondsSinceEpoch;
      final lastCheck = prefs.getInt(_keyUpdateLastCheck) ?? 0;
      final due = force ||
          now - lastCheck >= kUpdateCheckInterval.inMilliseconds ||
          now < lastCheck;
      if (!due) return true;

      final latest = await _updateChecker.fetchLatestRelease();
      if (latest == null) {
        // Offline or GitHub unreachable: try again on the next launch.
        return false;
      }
      await prefs.setInt(_keyUpdateLastCheck, now);
      await prefs.setInt(_keyUpdateLatestBuild, latest.buildNumber);
      await prefs.setString(_keyUpdateLatestVersion, latest.versionName);
      await prefs.setString(_keyUpdateLatestUrl, latest.downloadUrl);
      _applyCachedRelease(prefs);
      return true;
    } catch (_) {
      return false;
    } finally {
      _isCheckingForUpdates = false;
      notifyListeners();
    }
  }

  void _applyCachedRelease(SharedPreferences prefs) {
    final build = prefs.getInt(_keyUpdateLatestBuild);
    final version = prefs.getString(_keyUpdateLatestVersion);
    final url = prefs.getString(_keyUpdateLatestUrl);
    final installed = _installedBuild;
    if (build == null || version == null || url == null || installed == null ||
        build <= installed) {
      _availableUpdate = null;
      _updateNoticeDismissed = false;
      return;
    }
    _availableUpdate =
        LatestRelease(buildNumber: build, versionName: version, downloadUrl: url);
    _updateNoticeDismissed = prefs.getInt(_keyUpdateDismissedBuild) == build;
  }

  /// Hides the home-screen notice until an even newer release shows up.
  Future<void> dismissUpdateNotice() async {
    final update = _availableUpdate;
    if (update == null) return;
    _updateNoticeDismissed = true;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyUpdateDismissedBuild, update.buildNumber);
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
