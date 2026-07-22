import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DBHelper {
  static final DBHelper instance = DBHelper._init();
  static Database? _database;

  DBHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('recall_space.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
      onConfigure: _onConfigure,
    );
  }

  Future<void> _onConfigure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  Future<void> _createDB(Database db, int version) async {
    const idType = 'TEXT PRIMARY KEY';
    const textType = 'TEXT NOT NULL';
    const textNullable = 'TEXT';
    const intType = 'INTEGER NOT NULL DEFAULT 0';

    // Locations table
    await db.execute('''
      CREATE TABLE locations (
        id $idType,
        name $textType UNIQUE,
        is_favorite $intType,
        created_at $textType
      )
    ''');

    // Items table
    await db.execute('''
      CREATE TABLE items (
        id $idType,
        name $textType,
        category $textType,
        location_id $textType,
        image_path $textNullable,
        notes $textNullable,
        reminder_time $textNullable,
        is_favorite $intType,
        created_at $textType,
        updated_at $textType,
        FOREIGN KEY (location_id) REFERENCES locations (id) ON DELETE SET NULL
      )
    ''');

    // Movement History table
    await db.execute('''
      CREATE TABLE movement_history (
        id $idType,
        item_id $textType,
        from_location_name $textType,
        to_location_name $textType,
        moved_at $textType,
        notes $textNullable,
        FOREIGN KEY (item_id) REFERENCES items (id) ON DELETE CASCADE
      )
    ''');

    // Reminders table
    await db.execute('''
      CREATE TABLE reminders (
        id $idType,
        item_id $textType,
        scheduled_at $textType,
        is_completed $intType,
        FOREIGN KEY (item_id) REFERENCES items (id) ON DELETE CASCADE
      )
    ''');

    // Favorites table (junction/cache for quick queries)
    await db.execute('''
      CREATE TABLE favorites (
        id $idType,
        entity_type $textType, -- 'item' or 'location'
        entity_id $textType,
        created_at $textType,
        UNIQUE(entity_type, entity_id)
      )
    ''');
  }

  Future<void> close() async {
    final db = _database;
    if (db != null) {
      await db.close();
    }
  }
}
