import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import '../models/meal.dart';

class DatabaseService {
  static Database? _database;
  static const String tableName = 'favorites';
  static bool _initialized = false;

  static void initializeFfi() {
    if (!_initialized && (Platform.isWindows || Platform.isLinux)) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
      _initialized = true;
    }
  }

  Future<Database> get database async {
    initializeFfi();
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path;
    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      final directory = await getApplicationDocumentsDirectory();
      path = join(directory.path, 'recipe_finder.db');
    } else {
      path = join(await getDatabasesPath(), 'recipe_finder.db');
    }
    return await openDatabase(path, version: 1, onCreate: _onCreate);
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $tableName (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        category TEXT,
        area TEXT,
        instructions TEXT,
        thumbnail TEXT,
        tags TEXT,
        youtube TEXT,
        source TEXT,
        ingredients TEXT,
        measures TEXT
      )
    ''');
  }

  // Add meal to favorites
  Future<int> addFavorite(Meal meal) async {
    final db = await database;
    return await db.insert(
      tableName,
      meal.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // Remove meal from favorites
  Future<int> removeFavorite(String mealId) async {
    final db = await database;
    return await db.delete(tableName, where: 'id = ?', whereArgs: [mealId]);
  }

  // Get all favorite meals
  Future<List<Meal>> getFavorites() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(tableName);
    return List.generate(maps.length, (i) => Meal.fromMap(maps[i]));
  }

  // Check if meal is favorite
  Future<bool> isFavorite(String mealId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      tableName,
      where: 'id = ?',
      whereArgs: [mealId],
    );
    return maps.isNotEmpty;
  }

  // Toggle favorite status
  Future<bool> toggleFavorite(Meal meal) async {
    final isFav = await isFavorite(meal.id);
    if (isFav) {
      await removeFavorite(meal.id);
      return false;
    } else {
      await addFavorite(meal);
      return true;
    }
  }
}
