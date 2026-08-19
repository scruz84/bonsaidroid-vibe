import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import 'models.dart';

/// Local SQLite database. It mirrors the original Android/Room schema so that
/// a backup produced on Android can be imported seamlessly on Flutter and
/// vice-versa.
class AppDatabase {
  AppDatabase._();

  static Database? _db;

  static Future<Database> get instance async {
    _db ??= await _open();
    return _db!;
  }

  static Future<Database> _open() async {
    final dir = await getDatabasesPath();
    final path = join(dir, 'plant_database.db');
    return openDatabase(
      path,
      version: 5,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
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
        await db.execute('''
          CREATE TABLE work_logs (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            plantId INTEGER NOT NULL,
            plantName TEXT NOT NULL,
            taskType TEXT NOT NULL,
            workDate INTEGER NOT NULL,
            notes TEXT NOT NULL,
            rating INTEGER NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE plant_photos (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            plantId INTEGER NOT NULL,
            imageUri TEXT NOT NULL,
            notes TEXT NOT NULL,
            addedDate INTEGER NOT NULL
          )
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        // Destructive migration to keep the schema in sync (mirrors the
        // original fallbackToDestructiveMigration behavior).
        await db.execute('DROP TABLE IF EXISTS plants');
        await db.execute('DROP TABLE IF EXISTS work_logs');
        await db.execute('DROP TABLE IF EXISTS plant_photos');
        await _createAll(db);
      },
    );
  }

  static Future<void> _createAll(Database db) async {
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
    await db.execute('''
      CREATE TABLE work_logs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        plantId INTEGER NOT NULL,
        plantName TEXT NOT NULL,
        taskType TEXT NOT NULL,
        workDate INTEGER NOT NULL,
        notes TEXT NOT NULL,
        rating INTEGER NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE plant_photos (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        plantId INTEGER NOT NULL,
        imageUri TEXT NOT NULL,
        notes TEXT NOT NULL,
        addedDate INTEGER NOT NULL
      )
    ''');
  }

  static Future<void> close() async {
    _db?.close();
    _db = null;
  }
}

/// Repository exposing all persistence operations used by the app.
class PlantRepository {
  Future<Database> get _db async => AppDatabase.instance;

  /// Plants ordered by name ascending.
  Future<List<Plant>> getAllPlants() async {
    final db = await _db;
    final rows = await db.query('plants', orderBy: 'name ASC');
    return rows.map(Plant.fromMap).toList();
  }

  Future<Plant?> getPlantById(int id) async {
    final db = await _db;
    final rows = await db.query('plants', where: 'id = ?', whereArgs: [id], limit: 1);
    if (rows.isEmpty) return null;
    return Plant.fromMap(rows.first);
  }

  /// Work logs ordered by date descending (newest first).
  Future<List<PlantWorkLog>> getAllWorkLogs() async {
    final db = await _db;
    final rows = await db.query('work_logs', orderBy: 'workDate DESC');
    return rows.map(PlantWorkLog.fromMap).toList();
  }

  Future<List<PlantWorkLog>> getWorkLogsByPlant(int plantId) async {
    final db = await _db;
    final rows = await db.query('work_logs',
        where: 'plantId = ?', whereArgs: [plantId], orderBy: 'workDate DESC');
    return rows.map(PlantWorkLog.fromMap).toList();
  }

  Future<int> insertPlant(Plant plant) async {
    final db = await _db;
    return db.insert('plants', plant.toMap());
  }

  Future<void> updatePlant(Plant plant) async {
    final db = await _db;
    await db.update('plants', plant.toMap(), where: 'id = ?', whereArgs: [plant.id]);
  }

  /// Deletes a plant together with its cascading work logs and photos.
  Future<void> deletePlant(int id) async {
    final db = await _db;
    await db.delete('work_logs', where: 'plantId = ?', whereArgs: [id]);
    await db.delete('plant_photos', where: 'plantId = ?', whereArgs: [id]);
    await db.delete('plants', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> insertWorkLog(PlantWorkLog log) async {
    final db = await _db;
    return db.insert('work_logs', log.toMap());
  }

  Future<void> updateWorkLog(PlantWorkLog log) async {
    final db = await _db;
    await db.update('work_logs', log.toMap(), where: 'id = ?', whereArgs: [log.id]);
  }

  Future<void> deleteWorkLog(int id) async {
    final db = await _db;
    await db.delete('work_logs', where: 'id = ?', whereArgs: [id]);
  }

  /// All evolution photos across every plant, used by backup export.
  Future<List<PlantPhoto>> getAllPlantPhotos() async {
    final db = await _db;
    final rows = await db.query('plant_photos', orderBy: 'addedDate DESC');
    return rows.map(PlantPhoto.fromMap).toList();
  }

  Future<List<PlantPhoto>> getPhotosByPlant(int plantId) async {
    final db = await _db;
    final rows = await db.query('plant_photos',
        where: 'plantId = ?', whereArgs: [plantId], orderBy: 'addedDate DESC');
    return rows.map(PlantPhoto.fromMap).toList();
  }

  Future<int> insertPlantPhoto(PlantPhoto photo) async {
    final db = await _db;
    return db.insert('plant_photos', photo.toMap());
  }

  Future<void> updatePlantPhoto(PlantPhoto photo) async {
    final db = await _db;
    await db.update('plant_photos', photo.toMap(),
        where: 'id = ?', whereArgs: [photo.id]);
  }

  Future<void> deletePlantPhoto(int id) async {
    final db = await _db;
    await db.delete('plant_photos', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> clearAllData() async {
    final db = await _db;
    await db.delete('plant_photos');
    await db.delete('work_logs');
    await db.delete('plants');
  }
}