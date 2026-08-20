import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:bonsaidroid_vibe/data/models.dart';
import 'package:bonsaidroid_vibe/data/plant_database.dart';
import 'package:bonsaidroid_vibe/data/work_task_type.dart';
import 'package:bonsaidroid_vibe/state/app_view_model.dart';
import 'package:bonsaidroid_vibe/theme/app_theme.dart';

/// Fakes the app documents directory so photo-persistence and backup
/// export/import (which use `path_provider` under the hood) work without a
/// real platform channel.
class _FakePathProviderPlatform extends PathProviderPlatform {
  _FakePathProviderPlatform(this.path);
  final String path;

  @override
  Future<String?> getApplicationDocumentsPath() async => path;
}

/// Builds a minimal single-plant-photo backup zip the same way
/// `AppViewModel.exportBackup` would, for hand-built-fixture tests below.
Uint8List _buildBackupZip(Map<String, dynamic> manifest,
    {Map<String, List<int>> photoFiles = const {}}) {
  final archive = Archive();
  final manifestBytes =
      utf8.encode(const JsonEncoder.withIndent('  ').convert(manifest));
  archive.addFile(ArchiveFile('manifest.json', manifestBytes.length, manifestBytes));
  for (final entry in photoFiles.entries) {
    archive.addFile(ArchiveFile(entry.key, entry.value.length, entry.value));
  }
  return Uint8List.fromList(ZipEncoder().encode(archive));
}

/// Polls until the view model's initial async load (SharedPreferences +
/// first DB read) has completed — mirrors widget_test.dart's _waitForLoad,
/// but without a WidgetTester/pump loop since these tests never pump a
/// widget tree.
Future<void> _waitForLoad(AppViewModel vm) async {
  var attempts = 0;
  while (vm.isLoading && attempts < 50) {
    await Future<void>.delayed(const Duration(milliseconds: 20));
    attempts++;
  }
}

void main() {
  late Directory fakeDocumentsDir;

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    final databasesPath = await databaseFactory.getDatabasesPath();
    final dbFile = File(join(databasesPath, 'plant_database.db'));
    if (dbFile.existsSync()) dbFile.deleteSync();

    fakeDocumentsDir = Directory.systemTemp.createTempSync('bonsaidroid_test_docs');
    PathProviderPlatform.instance = _FakePathProviderPlatform(fakeDocumentsDir.path);
  });

  tearDownAll(() {
    if (fakeDocumentsDir.existsSync()) fakeDocumentsDir.deleteSync(recursive: true);
  });

  setUp(() async {
    // Fresh preferences and a clean DB before every test, so tests don't
    // leak plants/logs/prefs into each other. AppDatabase caches its
    // connection in a static singleton, so it must be closed before the
    // underlying file is deleted out from under it — deleting the file with
    // a connection still open corrupts that connection for the rest of the
    // process (surfaces as spurious "readonly database" errors).
    SharedPreferences.setMockInitialValues({});
    await AppDatabase.close();
    final databasesPath = await databaseFactory.getDatabasesPath();
    final dbFile = File(join(databasesPath, 'plant_database.db'));
    if (dbFile.existsSync()) dbFile.deleteSync();
  });

  tearDownAll(() async {
    await AppDatabase.close();
  });

  group('plant CRUD', () {
    test('addPlant/updatePlant/deletePlant', () async {
      final vm = AppViewModel();
      await _waitForLoad(vm);

      expect(vm.plants, isEmpty);

      await vm.addPlant(name: 'Ficus', type: 'higuera', acquiredDate: 1000);
      expect(vm.plants, hasLength(1));
      final added = vm.plants.single;
      expect(added.name, 'Ficus');
      expect(added.type, 'higuera');

      await vm.updatePlant(added.copyWith(name: 'Ficus Renamed'));
      expect(vm.plants.single.name, 'Ficus Renamed');

      await vm.deletePlant(added.id);
      expect(vm.plants, isEmpty);
    });

    test('addPlant persists style, price and purchaseLocation', () async {
      final vm = AppViewModel();
      await _waitForLoad(vm);

      await vm.addPlant(
        name: 'Ficus',
        acquiredDate: 1000,
        style: 'Chokkan',
        price: 49.99,
        purchaseLocation: 'Vivero El Bonsái',
      );
      final added = vm.plants.single;
      expect(added.style, 'Chokkan');
      expect(added.price, 49.99);
      expect(added.purchaseLocation, 'Vivero El Bonsái');

      await vm.updatePlant(added.copyWith(style: 'Moyogi', price: 60));
      final updated = vm.plants.single;
      expect(updated.style, 'Moyogi');
      expect(updated.price, 60);
      expect(updated.purchaseLocation, 'Vivero El Bonsái');
    });

    test('deletePlant cascades its work logs', () async {
      final vm = AppViewModel();
      await _waitForLoad(vm);

      await vm.addPlant(name: 'Ficus', acquiredDate: 1000);
      final plant = vm.plants.single;
      await vm.addWorkLog(
          plantId: plant.id, plantName: plant.name, taskType: 'WATERING');
      expect(vm.workLogs, hasLength(1));

      await vm.deletePlant(plant.id);
      expect(vm.workLogs, isEmpty);
    });

    test('deletePlant clears a matching plant filter', () async {
      final vm = AppViewModel();
      await _waitForLoad(vm);

      await vm.addPlant(name: 'Ficus', acquiredDate: 1000);
      final plant = vm.plants.single;
      vm.setFilterPlantId(plant.id);
      expect(vm.filterPlantId, plant.id);

      await vm.deletePlant(plant.id);
      expect(vm.filterPlantId, isNull);
    });
  });

  group('work log CRUD', () {
    test('addWorkLog/updateWorkLog/deleteWorkLog', () async {
      final vm = AppViewModel();
      await _waitForLoad(vm);
      await vm.addPlant(name: 'Ficus', acquiredDate: 1000);
      final plant = vm.plants.single;

      await vm.addWorkLog(
          plantId: plant.id,
          plantName: plant.name,
          taskType: 'WATERING',
          rating: 4);
      expect(vm.workLogs, hasLength(1));
      final log = vm.workLogs.single;
      expect(log.rating, 4);

      await vm.updateWorkLog(log.copyWith(rating: 2));
      expect(vm.workLogs.single.rating, 2);

      await vm.deleteWorkLog(log.id);
      expect(vm.workLogs, isEmpty);
    });
  });

  group('photo CRUD', () {
    test('addPlantPhoto/updatePlantPhoto/deletePlantPhoto', () async {
      final vm = AppViewModel();
      await _waitForLoad(vm);
      await vm.addPlant(name: 'Ficus', acquiredDate: 1000);
      final plant = vm.plants.single;

      await vm.addPlantPhoto(plantId: plant.id, imageUri: '/a.jpg', notes: 'n1');
      final photos = await vm.getPhotosForPlant(plant.id);
      expect(photos, hasLength(1));

      final photo = photos.single;
      await vm.updatePlantPhoto(photo.copyWith(notes: 'updated'));
      final updated = await vm.getPhotosForPlant(plant.id);
      expect(updated.single.notes, 'updated');

      await vm.deletePlantPhoto(photo.id);
      final afterDelete = await vm.getPhotosForPlant(plant.id);
      expect(afterDelete, isEmpty);
    });

    test('addPlantPhoto copies a real picked file into app-owned storage '
        'instead of keeping the raw (OS-cache) picker path', () async {
      final vm = AppViewModel();
      await _waitForLoad(vm);
      await vm.addPlant(name: 'Ficus', acquiredDate: 1000);
      final plant = vm.plants.single;

      final sourceFile = File(join(fakeDocumentsDir.path, 'picker_cache_source.jpg'));
      await sourceFile.writeAsBytes([1, 2, 3, 4]);

      await vm.addPlantPhoto(plantId: plant.id, imageUri: sourceFile.path);
      final photo = (await vm.getPhotosForPlant(plant.id)).single;

      expect(photo.imageUri, isNot(sourceFile.path));
      expect(await File(photo.imageUri).readAsBytes(), [1, 2, 3, 4]);
    });

    test('addPlantPhoto keeps a bundled Flutter asset path unchanged '
        '(no bundled illustrations ship today, but the mechanism is '
        'general-purpose)', () async {
      final vm = AppViewModel();
      await _waitForLoad(vm);
      await vm.addPlant(name: 'Ficus', acquiredDate: 1000);
      final plant = vm.plants.single;

      await vm.addPlantPhoto(
          plantId: plant.id, imageUri: 'assets/some_illustration.png');
      final photo = (await vm.getPhotosForPlant(plant.id)).single;

      expect(photo.imageUri, 'assets/some_illustration.png');
    });
  });

  group('filteredWorkLogs', () {
    test('search query matches plant name, notes, or task type', () async {
      final vm = AppViewModel();
      await _waitForLoad(vm);
      await vm.addPlant(name: 'Ficus', acquiredDate: 1000);
      final plant = vm.plants.single;
      await vm.addWorkLog(
          plantId: plant.id,
          plantName: plant.name,
          taskType: 'WATERING',
          notes: 'special note');

      vm.setSearchQuery('ficus');
      expect(vm.filteredWorkLogs, hasLength(1));
      vm.setSearchQuery('special');
      expect(vm.filteredWorkLogs, hasLength(1));
      vm.setSearchQuery('watering');
      expect(vm.filteredWorkLogs, hasLength(1));
      vm.setSearchQuery('no match at all');
      expect(vm.filteredWorkLogs, isEmpty);
    });

    test('task-type filter toggles off when tapped again', () async {
      final vm = AppViewModel();
      await _waitForLoad(vm);
      await vm.addPlant(name: 'Ficus', acquiredDate: 1000);
      final plant = vm.plants.single;
      await vm.addWorkLog(
          plantId: plant.id, plantName: plant.name, taskType: 'WATERING');
      // A second work log via the normal addWorkLog path is exercised by the
      // dedicated regression group below — here just seed one directly via
      // the repository, with an explicit id clear of whatever the prior
      // addWorkLog call above autoincremented to, since that's not what this
      // test is about.
      await PlantRepository().insertWorkLog(PlantWorkLog(
          id: 999, plantId: plant.id, plantName: plant.name, taskType: 'PRUNING'));

      final reloaded = AppViewModel();
      await _waitForLoad(reloaded);

      reloaded.setFilterTaskType(WorkTaskType.watering);
      expect(reloaded.filteredWorkLogs, hasLength(1));
      expect(reloaded.filteredWorkLogs.single.taskType, 'WATERING');

      reloaded.setFilterTaskType(WorkTaskType.watering);
      expect(reloaded.filterTaskType, isNull);
      expect(reloaded.filteredWorkLogs, hasLength(2));
    });

    test('plant-id filter combines (AND) with search and task-type filters', () async {
      final vm = AppViewModel();
      await _waitForLoad(vm);
      await vm.addPlant(name: 'Ficus', acquiredDate: 1000);
      final ficus = vm.plants.single;
      await vm.addWorkLog(
          plantId: ficus.id, plantName: ficus.name, taskType: 'WATERING');

      // A second plant+log via the normal addPlant/addWorkLog path is
      // exercised by the dedicated regression group below — here just seed
      // directly via the repository, with explicit ids clear of whatever the
      // prior addPlant/addWorkLog calls above autoincremented to.
      final repo = PlantRepository();
      await repo.insertPlant(Plant(id: 99, name: 'Olivo', acquiredDate: 1000, addedDate: 1000));
      await repo.insertWorkLog(
          PlantWorkLog(id: 999, plantId: 99, plantName: 'Olivo', taskType: 'WATERING'));

      final reloaded = AppViewModel();
      await _waitForLoad(reloaded);

      reloaded.setFilterPlantId(ficus.id);
      reloaded.setFilterTaskType(WorkTaskType.watering);
      expect(reloaded.filteredWorkLogs, hasLength(1));
      expect(reloaded.filteredWorkLogs.single.plantName, 'Ficus');
    });
  });

  group('backup export/import', () {
    test('exportBackup -> importBackup round-trip preserves evolution photos '
        'and their actual image bytes (regression: photos used to be dropped '
        'entirely, since exportBackup never serialized plant_photos)', () async {
      final vm = AppViewModel();
      await _waitForLoad(vm);
      await vm.addPlant(name: 'Ficus', acquiredDate: 1000);
      final plant = vm.plants.single;

      final sourceFile = File(join(fakeDocumentsDir.path, 'evolution_source.jpg'));
      await sourceFile.writeAsBytes([9, 8, 7, 6, 5]);
      await vm.addPlantPhoto(
          plantId: plant.id, imageUri: sourceFile.path, notes: 'first bloom');
      final persistedPhoto = (await vm.getPhotosForPlant(plant.id)).single;
      await vm.updatePlantProfilePhoto(plant.id, persistedPhoto.imageUri);

      final zipBytes = await vm.exportBackup();

      await vm.clearAllData();
      expect(vm.plants, isEmpty);

      await vm.importBackup(zipBytes);

      final restoredPlant = vm.plants.single;
      final restoredPhotos = await vm.getPhotosForPlant(restoredPlant.id);
      expect(restoredPhotos, hasLength(1));
      expect(restoredPhotos.single.notes, 'first bloom');
      expect(restoredPhotos.single.imageUri, isNot(persistedPhoto.imageUri));
      expect(await File(restoredPhotos.single.imageUri).readAsBytes(), [9, 8, 7, 6, 5]);

      expect(restoredPlant.profileImageUri, isNot(persistedPhoto.imageUri));
      expect(await File(restoredPlant.profileImageUri!).readAsBytes(), [9, 8, 7, 6, 5]);
    });

    test('exportBackup -> importBackup round-trip preserves multiple evolution photos '
        'across multiple plants, only one of which is set as profile', () async {
      final vm = AppViewModel();
      await _waitForLoad(vm);

      await vm.addPlant(name: 'Jade', acquiredDate: 1000);
      await vm.addPlant(name: 'Olivo', acquiredDate: 1000);
      final jade = vm.plants.firstWhere((p) => p.name == 'Jade');
      final olivo = vm.plants.firstWhere((p) => p.name == 'Olivo');

      Future<PlantPhoto> addPhoto(
          Plant plant, String filename, List<int> bytes, String marker) async {
        final sourceFile = File(join(fakeDocumentsDir.path, filename));
        await sourceFile.writeAsBytes(bytes);
        await vm.addPlantPhoto(plantId: plant.id, imageUri: sourceFile.path, notes: marker);
        final photos = await vm.getPhotosForPlant(plant.id);
        return photos.firstWhere((p) => p.notes == marker);
      }

      final jadePhoto1 = await addPhoto(jade, 'jade1.jpg', [1, 1, 1], 'jade-1');
      final jadePhoto2 = await addPhoto(jade, 'jade2.jpg', [2, 2, 2], 'jade-2');
      final olivoPhoto1 = await addPhoto(olivo, 'olivo1.jpg', [3, 3, 3], 'olivo-1');

      // Only Jade has a profile photo set, and it's jadePhoto2 (not the
      // first one added) — Olivo's profile stays unset, matching a plant
      // with evolution photos but no chosen profile picture.
      await vm.updatePlantProfilePhoto(jade.id, jadePhoto2.imageUri);

      final zipBytes = await vm.exportBackup();
      await vm.clearAllData();
      expect(vm.plants, isEmpty);

      await vm.importBackup(zipBytes);

      final restoredJade = vm.plants.firstWhere((p) => p.name == 'Jade');
      final restoredOlivo = vm.plants.firstWhere((p) => p.name == 'Olivo');

      final restoredJadePhotos = await vm.getPhotosForPlant(restoredJade.id);
      final restoredOlivoPhotos = await vm.getPhotosForPlant(restoredOlivo.id);

      expect(restoredJadePhotos, hasLength(2));
      expect(restoredOlivoPhotos, hasLength(1));

      final jadeBytes = <List<int>>[];
      for (final photo in restoredJadePhotos) {
        jadeBytes.add(await File(photo.imageUri).readAsBytes());
      }
      expect(jadeBytes, containsAll([
        [1, 1, 1],
        [2, 2, 2],
      ]));
      expect(await File(restoredOlivoPhotos.single.imageUri).readAsBytes(), [3, 3, 3]);

      expect(restoredJade.profileImageUri, isNotNull);
      expect(await File(restoredJade.profileImageUri!).readAsBytes(), [2, 2, 2]);
      expect(restoredOlivo.profileImageUri, isNull);

      // Sanity check the original photo objects too, so a future edit that
      // breaks addPlantPhoto itself fails loudly here instead of only in
      // the restored-side assertions above.
      expect(jadePhoto1.imageUri, isNot(jadePhoto2.imageUri));
      expect(olivoPhoto1.plantId, olivo.id);
    });

    test('exportBackup -> importBackup round-trip preserves data (single plant)', () async {
      final vm = AppViewModel();
      await _waitForLoad(vm);
      await vm.addPlant(name: 'Ficus', type: 'higuera', acquiredDate: 1000);
      final plant = vm.plants.single;
      await vm.addWorkLog(
          plantId: plant.id,
          plantName: plant.name,
          taskType: 'WATERING',
          notes: 'backup note',
          rating: 4);

      final zipBytes = await vm.exportBackup();
      final archive = ZipDecoder().decodeBytes(zipBytes);
      final manifest = jsonDecode(
              utf8.decode(archive.findFile('manifest.json')!.content as List<int>))
          as Map<String, dynamic>;
      expect(manifest['plants'], hasLength(1));
      expect(manifest['work_logs'], hasLength(1));

      // importBackup ADDS to existing data (it doesn't replace), matching
      // its native counterpart's "merge" semantics — clear first to test a
      // clean round-trip into an empty database (importing into a
      // non-empty one hits the bug documented below).
      await vm.clearAllData();
      expect(vm.plants, isEmpty);

      await vm.importBackup(zipBytes);
      expect(vm.plants, hasLength(1));
      expect(vm.plants.single.name, 'Ficus');
      expect(vm.plants.single.type, 'higuera');
      expect(vm.workLogs, hasLength(1));
      expect(vm.workLogs.single.notes, 'backup note');
      expect(vm.workLogs.single.rating, 4);
    });

    test('importBackup remaps a work log\'s plantId to the newly-inserted plant\'s id',
        () async {
      final vm = AppViewModel();
      await _waitForLoad(vm);

      // Hand-built backup zip (rather than a real export) so the
      // originally-exported plant id (5) is deliberately different from
      // whatever id it's assigned on import — a real export's first-ever
      // plant would itself be id 0 (see the bug group below), which would
      // make the "did remapping actually change anything" assertion
      // trivially true instead of meaningful.
      final zipBytes = _buildBackupZip({
        'version': 2,
        'plants': [
          {
            'id': 5,
            'name': 'Ficus',
            'type': '',
            'location': '',
            'emoji': '🪴',
            'addedDate': 1000,
            'acquiredDate': 1000,
            'notes': '',
          }
        ],
        'work_logs': [
          {
            'id': 1,
            'plantId': 5,
            'plantName': 'Ficus',
            'taskType': 'WATERING',
            'workDate': 1000,
            'notes': '',
            'rating': 5,
          }
        ],
      });

      await vm.importBackup(zipBytes);

      final imported = vm.plants.single;
      expect(imported.name, 'Ficus');
      expect(imported.id, isNot(5));
      expect(vm.workLogs.single.plantId, imported.id);
    });

    test('clearAllData empties plants, logs, and resets active filters', () async {
      final vm = AppViewModel();
      await _waitForLoad(vm);
      await vm.addPlant(name: 'Ficus', acquiredDate: 1000);
      final plant = vm.plants.single;
      await vm.addWorkLog(
          plantId: plant.id, plantName: plant.name, taskType: 'WATERING');
      vm.setFilterPlantId(plant.id);
      vm.setFilterTaskType(WorkTaskType.watering);

      await vm.clearAllData();

      expect(vm.plants, isEmpty);
      expect(vm.workLogs, isEmpty);
      expect(vm.filterPlantId, isNull);
      expect(vm.filterTaskType, isNull);
    });
  });

  group('persisted preferences survive a fresh AppViewModel (simulated restart)', () {
    test('theme mode', () async {
      final vm = AppViewModel();
      await _waitForLoad(vm);
      await vm.setThemeMode(ThemeModeSetting.dark);

      final restarted = AppViewModel();
      await _waitForLoad(restarted);
      expect(restarted.themeMode, ThemeModeSetting.dark);
    });

    test('language mode and resolvedLocale', () async {
      final vm = AppViewModel();
      await _waitForLoad(vm);
      await vm.setLanguageMode(LanguageModeSetting.fr);

      final restarted = AppViewModel();
      await _waitForLoad(restarted);
      expect(restarted.languageMode, LanguageModeSetting.fr);
      expect(restarted.resolvedLocale?.languageCode, 'fr');
    });

    test('system language mode resolves to a null locale', () async {
      final vm = AppViewModel();
      await _waitForLoad(vm);
      expect(vm.languageMode, LanguageModeSetting.system);
      expect(vm.resolvedLocale, isNull);
    });

    test('telemetry preference', () async {
      final vm = AppViewModel();
      await _waitForLoad(vm);
      expect(vm.isTelemetryEnabled, isTrue); // default

      await vm.setTelemetryEnabled(false);
      final restarted = AppViewModel();
      await _waitForLoad(restarted);
      expect(restarted.isTelemetryEnabled, isFalse);
    });

    test('hasSeenTelemetryPrompt defaults to false until completeTelemetryPrompt is called', () async {
      final vm = AppViewModel();
      await _waitForLoad(vm);
      expect(vm.hasSeenTelemetryPrompt, isFalse); // default: nothing sent yet

      await vm.completeTelemetryPrompt(true);
      expect(vm.hasSeenTelemetryPrompt, isTrue);
      expect(vm.isTelemetryEnabled, isTrue);

      final restarted = AppViewModel();
      await _waitForLoad(restarted);
      expect(restarted.hasSeenTelemetryPrompt, isTrue);
      expect(restarted.isTelemetryEnabled, isTrue);
    });

    test('completeTelemetryPrompt persists a declined choice too', () async {
      final vm = AppViewModel();
      await _waitForLoad(vm);

      await vm.completeTelemetryPrompt(false);
      expect(vm.hasSeenTelemetryPrompt, isTrue);
      expect(vm.isTelemetryEnabled, isFalse);

      final restarted = AppViewModel();
      await _waitForLoad(restarted);
      expect(restarted.hasSeenTelemetryPrompt, isTrue);
      expect(restarted.isTelemetryEnabled, isFalse);
    });
  });

  group('regression: sequential inserts get distinct autoincremented ids', () {
    // Plant()/PlantWorkLog()/PlantPhoto() all default their `id` field to 0
    // as a "not yet persisted" sentinel. toMap() now omits that key from the
    // generated INSERT statement whenever id == 0 (see Plant.toMap's doc
    // comment), leaving the column NULL so SQLite's real AUTOINCREMENT
    // assigns a fresh id — previously it inserted the literal 0 every time,
    // so only the very first row of each table could ever be inserted and
    // every subsequent add/import threw a UNIQUE-constraint exception. These
    // tests pin down the fixed behavior across every path that constructs a
    // fresh (id-less) model.

    test('minimal repro: omitting id from two inserts into an AUTOINCREMENT table '
        'assigns distinct ids', () async {
      final db = await databaseFactoryFfi.openDatabase(inMemoryDatabasePath);
      await db.execute(
          'CREATE TABLE t (id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT)');
      final firstId = await db.insert('t', {'name': 'a'});
      final secondId = await db.insert('t', {'name': 'b'});
      expect(secondId, isNot(firstId));
      await db.close();
    });

    test('adding a second plant succeeds with a distinct id', () async {
      final vm = AppViewModel();
      await _waitForLoad(vm);
      await vm.addPlant(name: 'First', acquiredDate: 1000);
      await vm.addPlant(name: 'Second', acquiredDate: 1000);

      expect(vm.plants, hasLength(2));
      expect(vm.plants.map((p) => p.id).toSet(), hasLength(2));
    });

    test('adding a second work log for the same plant succeeds with a distinct id',
        () async {
      final vm = AppViewModel();
      await _waitForLoad(vm);
      await vm.addPlant(name: 'Ficus', acquiredDate: 1000);
      final plant = vm.plants.single;
      await vm.addWorkLog(
          plantId: plant.id, plantName: plant.name, taskType: 'WATERING');
      await vm.addWorkLog(
          plantId: plant.id, plantName: plant.name, taskType: 'PRUNING');

      expect(vm.workLogs, hasLength(2));
      expect(vm.workLogs.map((l) => l.id).toSet(), hasLength(2));
    });

    test('addWorkLogsForPlants (bulk "log for N plants") gives every log its own id',
        () async {
      final vm = AppViewModel();
      await _waitForLoad(vm);
      await vm.addPlant(name: 'Ficus', acquiredDate: 1000);
      await vm.addPlant(name: 'Olivo', acquiredDate: 1000);
      expect(vm.plants, hasLength(2));

      await vm.addWorkLogsForPlants(plants: vm.plants, taskType: 'PRUNING');

      expect(vm.workLogs, hasLength(2));
      expect(vm.workLogs.map((l) => l.id).toSet(), hasLength(2));
    });

    test('importBackup succeeds and assigns fresh ids when the backup contains '
        'more than one plant', () async {
      final vm = AppViewModel();
      await _waitForLoad(vm);
      final zipBytes = _buildBackupZip({
        'version': 2,
        'plants': [
          {
            'id': 1,
            'name': 'A',
            'type': '',
            'location': '',
            'emoji': '🪴',
            'addedDate': 1,
            'acquiredDate': 1,
            'notes': '',
          },
          {
            'id': 2,
            'name': 'B',
            'type': '',
            'location': '',
            'emoji': '🪴',
            'addedDate': 1,
            'acquiredDate': 1,
            'notes': '',
          },
        ],
        'work_logs': <dynamic>[],
      });

      await vm.importBackup(zipBytes);

      expect(vm.plants, hasLength(2));
      expect(vm.plants.map((p) => p.id).toSet(), hasLength(2));
    });

    test('importBackup succeeds and assigns a fresh id when importing into an '
        'already-non-empty database', () async {
      final vm = AppViewModel();
      await _waitForLoad(vm);
      await vm.addPlant(name: 'Existing', acquiredDate: 1000);

      final zipBytes = _buildBackupZip({
        'version': 2,
        'plants': [
          {
            'id': 1,
            'name': 'Imported',
            'type': '',
            'location': '',
            'emoji': '🪴',
            'addedDate': 1,
            'acquiredDate': 1,
            'notes': '',
          },
        ],
        'work_logs': <dynamic>[],
      });

      await vm.importBackup(zipBytes);

      expect(vm.plants, hasLength(2));
      expect(vm.plants.map((p) => p.id).toSet(), hasLength(2));
    });
  });
}
