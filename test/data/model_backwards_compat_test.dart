// Guards the policy in DEVELOPMENT_RULES.md: changes to the data model
// or the SQLite schema must not break data that already exists on a user's
// device or in an already-exported backup. Extend these tests whenever a
// field or column is added, removed, renamed, or reinterpreted.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:bonsaidroid_vibe/data/models.dart';
import 'package:bonsaidroid_vibe/data/plant_database.dart';

void main() {
  group('Plant.fromMap/fromJson tolerate legacy-shaped data', () {
    test('fromMap defaults style/price/purchaseLocation when the row predates those columns', () {
      // Shape of a row written before `style`, `price` and
      // `purchaseLocation` existed as columns.
      final legacyRow = <String, Object?>{
        'id': 1,
        'name': 'Ficus',
        'type': 'higuera',
        'location': 'Terraza',
        'emoji': '🌳',
        'addedDate': 1000,
        'acquiredDate': 1000,
        'profileImageUri': null,
        'notes': '',
      };

      final plant = Plant.fromMap(legacyRow);

      expect(plant.name, 'Ficus');
      expect(plant.style, '');
      expect(plant.price, isNull);
      expect(plant.purchaseLocation, '');
      expect(plant.remindersEnabled, isTrue);
    });

    test('fromJson defaults style/price/purchaseLocation when the backup predates those fields', () {
      final legacyBackupEntry = <String, dynamic>{
        'id': 1,
        'name': 'Ficus',
        'type': 'higuera',
        'location': 'Terraza',
        'emoji': '🌳',
        'addedDate': 1000,
        'acquiredDate': 1000,
        'notes': '',
      };

      final plant = Plant.fromJson(legacyBackupEntry);

      expect(plant.name, 'Ficus');
      expect(plant.style, '');
      expect(plant.price, isNull);
      expect(plant.purchaseLocation, '');
      expect(plant.remindersEnabled, isTrue);
    });

    test('fromMap/fromJson ignore unknown keys from a newer app version instead of throwing', () {
      final rowFromTheFuture = <String, Object?>{
        'name': 'Ficus',
        'someFieldAddedLater': 'unexpected value',
        'anotherNewColumn': 42,
      };

      expect(() => Plant.fromMap(rowFromTheFuture), returnsNormally);
      expect(() => Plant.fromJson(rowFromTheFuture), returnsNormally);
      expect(Plant.fromMap(rowFromTheFuture).name, 'Ficus');
    });
  });

  group('PlantWorkLog/PlantPhoto tolerate legacy-shaped data', () {
    test('PlantWorkLog.fromMap defaults missing fields from an old row', () {
      final legacyRow = <String, Object?>{
        'id': 1,
        'plantId': 1,
        'plantName': 'Ficus',
        'taskType': 'Riego',
        'workDate': 1000,
      };

      final log = PlantWorkLog.fromMap(legacyRow);

      expect(log.notes, '');
      expect(log.rating, 5);
    });

    test('PlantPhoto.fromMap defaults missing fields from an old row', () {
      final legacyRow = <String, Object?>{
        'id': 1,
        'plantId': 1,
        'addedDate': 1000,
      };

      final photo = PlantPhoto.fromMap(legacyRow);

      expect(photo.imageUri, '');
      expect(photo.notes, '');
    });
  });

  // These lock down the exact key sets `toMap`/`toJson` write today. If one
  // of these assertions needs to change, that's a signal to stop and check
  // it against DEVELOPMENT_RULES.md (renames/removals need a
  // compatibility shim, not just an updated test).
  group('storage key contracts', () {
    test('Plant.toMap key set', () {
      final plant = Plant(
        id: 1,
        name: 'x',
        profileImageUri: '/a.jpg',
        price: 1.0,
      );
      expect(
        plant.toMap().keys.toSet(),
        {
          'id', 'name', 'type', 'location', 'emoji', 'addedDate',
          'acquiredDate', 'profileImageUri', 'notes', 'style', 'price',
          'purchaseLocation', 'remindersEnabled',
        },
      );
    });

    test('Plant.toJson key set (with all optional fields present)', () {
      final plant = Plant(id: 1, name: 'x', profileImageUri: '/a.jpg', price: 1.0);
      expect(
        plant.toJson().keys.toSet(),
        {
          'id', 'name', 'type', 'location', 'emoji', 'addedDate',
          'acquiredDate', 'profileImageUri', 'notes', 'style', 'price',
          'purchaseLocation', 'remindersEnabled',
        },
      );
    });

    test('PlantWorkLog.toMap/toJson key set', () {
      final log = PlantWorkLog(id: 1, plantId: 1, plantName: 'x', taskType: 't');
      const expected = {
        'id', 'plantId', 'plantName', 'taskType', 'workDate', 'notes', 'rating',
      };
      expect(log.toMap().keys.toSet(), expected);
      expect(log.toJson().keys.toSet(), expected);
    });

    test('PlantPhoto.toMap/toJson key set', () {
      final photo = PlantPhoto(id: 1, plantId: 1, imageUri: '/a.jpg');
      const expected = {'id', 'plantId', 'imageUri', 'notes', 'addedDate'};
      expect(photo.toMap().keys.toSet(), expected);
      expect(photo.toJson().keys.toSet(), expected);
    });
  });

  group('AppDatabase schema defaults legacy rows at the SQL layer', () {
    setUpAll(() {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    });

    setUp(() async {
      await AppDatabase.close();
      final databasesPath = await databaseFactory.getDatabasesPath();
      final dbFile = File(join(databasesPath, 'plant_database.db'));
      if (dbFile.existsSync()) dbFile.deleteSync();
    });

    tearDownAll(() async {
      await AppDatabase.close();
    });

    test('a row inserted without style/price/purchaseLocation reads back with column defaults', () async {
      final db = await AppDatabase.instance;
      // Insert the way a pre-style/price/purchaseLocation app version would
      // have: those columns are simply absent from the statement, so SQLite
      // applies the schema's own DEFAULT for them.
      final id = await db.insert('plants', {
        'name': 'Ficus',
        'type': 'higuera',
        'location': 'Terraza',
        'emoji': '🌳',
        'addedDate': 1000,
        'acquiredDate': 1000,
        'notes': '',
      });

      final rows = await db.query('plants', where: 'id = ?', whereArgs: [id]);
      final plant = Plant.fromMap(rows.single);

      expect(plant.style, '');
      expect(plant.purchaseLocation, '');
      expect(plant.price, isNull);
      expect(plant.remindersEnabled, isTrue);
    });

    test('a real v5 -> v6 upgrade backfills remindersEnabled on an existing plant', () async {
      // Unlike the "additive ALTER TABLE" test below (a self-contained demo
      // of the documented pattern), this exercises AppDatabase's actual
      // onUpgrade path end to end: open at the pre-remindersEnabled schema,
      // insert a plant the way a real installed app would have, then open
      // through AppDatabase.instance (now version 6) and confirm the
      // existing row survives with the new column backfilled to enabled.
      final databasesPath = await databaseFactory.getDatabasesPath();
      final path = join(databasesPath, 'plant_database.db');

      var db = await databaseFactory.openDatabase(
        path,
        options: OpenDatabaseOptions(
          version: 5,
          onCreate: (db, version) async {
            await db.execute('''
              CREATE TABLE plants (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                name TEXT NOT NULL,
                type TEXT NOT NULL,
                location TEXT NOT NULL,
                emoji TEXT NOT NULL,
                addedDate INTEGER NOT NULL,
                acquiredDate INTEGER NOT NULL,
                profileImageUri TEXT,
                notes TEXT NOT NULL,
                style TEXT NOT NULL DEFAULT '',
                price REAL,
                purchaseLocation TEXT NOT NULL DEFAULT ''
              )
            ''');
          },
        ),
      );
      final id = await db.insert('plants', {
        'name': 'Ficus',
        'type': 'higuera',
        'location': 'Terraza',
        'emoji': '🌳',
        'addedDate': 1000,
        'acquiredDate': 1000,
        'notes': 'pre-existing plant',
      });
      await db.close();

      final upgraded = await AppDatabase.instance;
      final rows = await upgraded.query('plants', where: 'id = ?', whereArgs: [id]);
      expect(rows, hasLength(1));
      final plant = Plant.fromMap(rows.single);
      expect(plant.name, 'Ficus');
      expect(plant.notes, 'pre-existing plant');
      expect(plant.remindersEnabled, isTrue);
    });
  });

  group('AppDatabase.onUpgrade regression guard', () {
    test('source contains no destructive DROP TABLE migration', () {
      final source = File('lib/data/plant_database.dart').readAsStringSync();
      expect(source.contains('DROP TABLE'), isFalse,
          reason: 'onUpgrade must stay additive-only per DEVELOPMENT_RULES.md — '
              'dropping/recreating tables wipes every existing install\'s data.');
    });

    test('an additive ALTER TABLE migration (the documented pattern) preserves existing rows', () async {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
      await AppDatabase.close();
      final databasesPath = await databaseFactory.getDatabasesPath();
      final dbPath = join(databasesPath, 'plant_database_migration_test.db');
      final dbFile = File(dbPath);
      if (dbFile.existsSync()) dbFile.deleteSync();

      // Simulate "today": open at version 5 with the real app schema and
      // insert a plant a user actually has.
      var db = await databaseFactory.openDatabase(
        dbPath,
        options: OpenDatabaseOptions(
          version: 5,
          onCreate: (db, version) async {
            await db.execute('''
              CREATE TABLE plants (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                name TEXT NOT NULL,
                type TEXT NOT NULL,
                location TEXT NOT NULL,
                emoji TEXT NOT NULL,
                addedDate INTEGER NOT NULL,
                acquiredDate INTEGER NOT NULL,
                profileImageUri TEXT,
                notes TEXT NOT NULL,
                style TEXT NOT NULL DEFAULT '',
                price REAL,
                purchaseLocation TEXT NOT NULL DEFAULT ''
              )
            ''');
          },
        ),
      );
      final id = await db.insert('plants', {
        'name': 'Ficus',
        'type': 'higuera',
        'location': 'Terraza',
        'emoji': '🌳',
        'addedDate': 1000,
        'acquiredDate': 1000,
        'notes': 'pre-existing plant',
      });
      await db.close();

      // Simulate "tomorrow": a hypothetical version-6 migration that adds a
      // column the documented, additive way — the pattern
      // DEVELOPMENT_RULES.md and plant_database.dart's onUpgrade
      // comment prescribe for any future schema change.
      db = await databaseFactory.openDatabase(
        dbPath,
        options: OpenDatabaseOptions(
          version: 6,
          onUpgrade: (db, oldVersion, newVersion) async {
            if (oldVersion < 6) {
              await db.execute(
                  "ALTER TABLE plants ADD COLUMN newField TEXT NOT NULL DEFAULT ''");
            }
          },
        ),
      );

      final rows = await db.query('plants', where: 'id = ?', whereArgs: [id]);
      expect(rows, hasLength(1));
      final row = rows.single;
      expect(row['name'], 'Ficus');
      expect(row['notes'], 'pre-existing plant');
      expect(row['newField'], ''); // backfilled by the ADD COLUMN default

      await db.close();
      if (dbFile.existsSync()) dbFile.deleteSync();
    });
  });
}
