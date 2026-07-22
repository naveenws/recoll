import 'package:sqflite/sqflite.dart';
import '../../core/database/db_helper.dart';
import '../../domain/models/item_model.dart';

class ItemRepository {
  final DBHelper _dbHelper = DBHelper.instance;

  Future<List<ItemModel>> getAllItems() async {
    final db = await _dbHelper.database;
    final result = await db.rawQuery('''
      SELECT 
        i.*, 
        l.name as location_name 
      FROM items i
      LEFT JOIN locations l ON i.location_id = l.id
      ORDER BY i.updated_at DESC
    ''');

    return result.map((map) => ItemModel.fromMap(map)).toList();
  }

  Future<List<ItemModel>> getItemsByLocation(String locationId) async {
    final db = await _dbHelper.database;
    final result = await db.rawQuery('''
      SELECT 
        i.*, 
        l.name as location_name 
      FROM items i
      LEFT JOIN locations l ON i.location_id = l.id
      WHERE i.location_id = ?
      ORDER BY i.updated_at DESC
    ''', [locationId]);

    return result.map((map) => ItemModel.fromMap(map)).toList();
  }

  Future<ItemModel?> getItemById(String id) async {
    final db = await _dbHelper.database;
    final result = await db.rawQuery('''
      SELECT 
        i.*, 
        l.name as location_name 
      FROM items i
      LEFT JOIN locations l ON i.location_id = l.id
      WHERE i.id = ?
    ''', [id]);

    if (result.isNotEmpty) {
      return ItemModel.fromMap(result.first);
    }
    return null;
  }

  Future<void> insertItem(ItemModel item) async {
    final db = await _dbHelper.database;
    await db.insert(
      'items',
      item.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> updateItem(ItemModel item) async {
    final db = await _dbHelper.database;
    await db.update(
      'items',
      item.toMap(),
      where: 'id = ?',
      whereArgs: [item.id],
    );
  }

  Future<void> deleteItem(String id) async {
    final db = await _dbHelper.database;
    await db.delete(
      'items',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> toggleFavorite(String id, bool isFavorite) async {
    final db = await _dbHelper.database;
    await db.update(
      'items',
      {'is_favorite': isFavorite ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<ItemModel>> searchItems(String query) async {
    if (query.trim().isEmpty) return getAllItems();

    final db = await _dbHelper.database;
    final searchPattern = '%${query.trim().toLowerCase()}%';
    final result = await db.rawQuery('''
      SELECT 
        i.*, 
        l.name as location_name 
      FROM items i
      LEFT JOIN locations l ON i.location_id = l.id
      WHERE LOWER(i.name) LIKE ? 
         OR LOWER(l.name) LIKE ?
         OR LOWER(i.category) LIKE ?
      ORDER BY i.updated_at DESC
    ''', [searchPattern, searchPattern, searchPattern]);

    return result.map((map) => ItemModel.fromMap(map)).toList();
  }

  Future<List<ItemModel>> getRecentItems({int limit = 5}) async {
    final db = await _dbHelper.database;
    final result = await db.rawQuery('''
      SELECT 
        i.*, 
        l.name as location_name 
      FROM items i
      LEFT JOIN locations l ON i.location_id = l.id
      ORDER BY i.updated_at DESC
      LIMIT ?
    ''', [limit]);

    return result.map((map) => ItemModel.fromMap(map)).toList();
  }

  Future<List<ItemModel>> getFavoriteItems() async {
    final db = await _dbHelper.database;
    final result = await db.rawQuery('''
      SELECT 
        i.*, 
        l.name as location_name 
      FROM items i
      LEFT JOIN locations l ON i.location_id = l.id
      WHERE i.is_favorite = 1
      ORDER BY i.updated_at DESC
    ''');

    return result.map((map) => ItemModel.fromMap(map)).toList();
  }
}
