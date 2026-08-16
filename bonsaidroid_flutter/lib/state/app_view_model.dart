import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/models.dart';
import '../data/plant_database.dart';
import '../data/work_task_type.dart';
import '../theme/app_theme.dart';

const _keyThemeMode = 'key_theme_mode';
const _keyTelemetryEnabled = 'key_telemetry_enabled';
const _keyLanguageMode = 'key_language_mode';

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

  bool _isTelemetryEnabled = true;
  bool get isTelemetryEnabled => _isTelemetryEnabled;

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
    _isTelemetryEnabled = prefs.getBool(_keyTelemetryEnabled) ?? true;
    await _reload();
    _isLoading = false;
    notifyListeners();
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

  Future<void> setTelemetryEnabled(bool enabled) async {
    _isTelemetryEnabled = enabled;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyTelemetryEnabled, enabled);
  }

  // --- Plants ---

  Future<void> addPlant({
    required String name,
    String type = '',
    String location = '',
    String emoji = '🪴',
    required int acquiredDate,
    String notes = '',
  }) async {
    await _repository.insertPlant(Plant(
      name: name.trim(),
      type: type.trim(),
      location: location.trim(),
      emoji: emoji.isEmpty ? '🪴' : emoji,
      acquiredDate: acquiredDate,
      notes: notes.trim(),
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
    await _repository.insertPlantPhoto(PlantPhoto(
      plantId: plantId,
      imageUri: imageUri,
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

  // --- Backup ---

  Future<void> clearAllData() async {
    await _repository.clearAllData();
    _filterPlantId = null;
    _filterTaskType = null;
    await _refreshAndNotify();
  }

  String exportBackup() {
    final root = {
      'version': 1,
      'plants': _plants.map((p) => p.toJson()).toList(),
      'work_logs': _workLogs.map((l) => l.toJson()).toList(),
    };
    return const JsonEncoder.withIndent('  ').convert(root);
  }

  Future<void> importBackup(String jsonString) async {
    final root = jsonDecode(jsonString) as Map<String, dynamic>;
    final plantsJson = root['plants'] as List<dynamic>;
    final logsJson = root['work_logs'] as List<dynamic>;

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
        profileImageUri: plant.profileImageUri,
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

    await _refreshAndNotify();
  }
}
