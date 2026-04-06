import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:logger/logger.dart';
import '../models/user_model.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    try {
      Logger().i('[DatabaseHelper] Initializing database...');
      _database = await _initDB('streakquest.db');
      Logger().i('[DatabaseHelper] Database initialized successfully');
      return _database!;
    } catch (e, stackTrace) {
      Logger().e('[DatabaseHelper] ERROR initializing database: $e');
      Logger().e('[DatabaseHelper] Stack trace: $stackTrace');
      rethrow;
    }
  }

  Future<Database> _initDB(String filePath) async {
    String path;

    if (kIsWeb) {
      // On web, just use the filename directly
      path = filePath;
      Logger().i('[DatabaseHelper] Running on WEB, using path: $path');
    } else {
      // On mobile/desktop, use the standard database path
      final dbPath = await getDatabasesPath();
      path = join(dbPath, filePath);
      Logger().i('[DatabaseHelper] Running on NATIVE, using path: $path');
    }

    Logger().i('[DatabaseHelper] Opening database at: $path');
    return await openDatabase(
      path,
      version: 4,
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }

  Future _onUpgrade(Database db, int oldVersion, int newVersion) async {
    Logger().i(
        '[DatabaseHelper] Upgrading database from v$oldVersion to v$newVersion');
    if (oldVersion < 2) {
      // Add streak columns to habits table
      await db.execute(
          'ALTER TABLE habits ADD COLUMN current_streak INTEGER DEFAULT 0');
      await db.execute(
          'ALTER TABLE habits ADD COLUMN longest_streak INTEGER DEFAULT 0');
      await db
          .execute('ALTER TABLE habits ADD COLUMN last_completed_date TEXT');
      Logger().i('[DatabaseHelper] Added streak columns to habits table');
    }
    if (oldVersion < 3) {
      await db.execute('ALTER TABLE user_stats ADD COLUMN profile_image TEXT');
      Logger().i('[DatabaseHelper] Added profile_image column to user_stats table');
    }
    if (oldVersion < 4) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS transactions (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          amount REAL NOT NULL,
          title TEXT NOT NULL,
          category TEXT NOT NULL,
          is_income INTEGER NOT NULL,
          date TEXT NOT NULL
        )
      ''');
      Logger().i('[DatabaseHelper] Created transactions table for old users');
    }
  }

  Future _createDB(Database db, int version) async {
    Logger().i('[DatabaseHelper] Creating database tables...');
    const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
    const textType = 'TEXT NOT NULL';
    const boolType = 'INTEGER NOT NULL';
    const intType = 'INTEGER NOT NULL';
    const realType = 'REAL NOT NULL';

    await db.execute('''
      CREATE TABLE habits (
        id $idType,
        title $textType,
        description TEXT,
        color $intType,
        icon_code $intType,
        frequency_type $textType,
        frequency_days TEXT,
        target_per_day $intType,
        created_at $textType,
        is_archived $boolType,
        current_streak INTEGER DEFAULT 0,
        longest_streak INTEGER DEFAULT 0,
        last_completed_date TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE habit_logs (
        id $idType,
        habit_id $intType,
        date $textType,
        value $intType,
        FOREIGN KEY (habit_id) REFERENCES habits (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE transactions (
        id $idType,
        amount $realType,
        title $textType,
        category $textType,
        is_income $boolType,
        date $textType
      )
    ''');

    await db.execute('''
      CREATE TABLE user_stats (
        id TEXT PRIMARY KEY,
        display_name $textType,
        profile_image TEXT,
        xp $intType,
        level $intType,
        coins $intType,
        total_habits_completed $intType,
        current_streak $intType,
        longest_streak $intType,
        last_active_date $textType
      )
    ''');
    Logger().i('[DatabaseHelper] Created user_stats table');

    // Seed Initial User
    await db.insert(
        'user_stats',
        UserStats(
                id: 'local_user',
                displayName: 'Adventurer',
                lastActiveDate: DateTime.now().toIso8601String().split('T')[0])
            .toSqlMap());
    Logger().i('[DatabaseHelper] Seeded initial user data');
  }

  Future<void> close() async {
    final db = await instance.database;
    db.close();
  }
}
