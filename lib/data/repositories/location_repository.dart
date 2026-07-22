import 'package:sqflite/sqflite.dart';
import '../../core/database/db_helper.dart';
import '../../domain/models/location_model.dart';

class LocationRepository {
  final DBHelper _dbHelper = DBHelper.instance;

  Future<List<LocationModel>> getAllLocations() async {
    final db = await _dbHelper.database;
    // LEFT JOIN items to count number of items in each location
    final result = await db.rawQuery('''
      SELECT 
        l.id, 
        l.name, 
        l.is_favorite, 
        l.created_at, 
        COUNT(i.id) as item_count
      FROM locations l
      LEFT JOIN items i ON l.id = i.location_id
      GROUP BY l.id
      ORDER BY l.name ASC
    ''');

    return result.map((map) => LocationModel.fromMap(map)).toList();
  }

  Future<LocationModel?> getLocationById(String id) async {
    final db = await _dbHelper.database;
    final result = await db.rawQuery('''
      SELECT 
        l.id, 
        l.name, 
        l.is_favorite, 
        l.created_at, 
        COUNT(i.id) as item_count
      FROM locations l
      LEFT JOIN items i ON l.id = i.location_id
      WHERE l.id = ?
      GROUP BY l.id
    ''', [id]);

    if (result.isNotEmpty) {
      return LocationModel.fromMap(result.first);
    }
    return null;
  }

  Future<void> insertLocation(LocationModel location) async {
    final db = await _dbHelper.database;
    await db.insert(
      'locations',
      location.toMap(),
      conflictAlgorithm: ConflictAlgorithm.fail,
    );
  }

  Future<void> updateLocation(LocationModel location) async {
    final db = await _dbHelper.database;
    await db.update(
      'locations',
      location.toMap(),
      where: 'id = ?',
      whereArgs: [location.id],
    );
  }

  Future<void> deleteLocation(String id) async {
    final db = await _dbHelper.database;
    await db.transaction((txn) async {
      // First update any items referencing this location to null or detached
      await txn.update(
        'items',
        {'location_id': null},
        where: 'location_id = ?',
        whereArgs: [id],
      );
      // Then delete location
      await txn.delete(
        'locations',
        where: 'id = ?',
        whereArgs: [id],
      );
    });
  }

  Future<void> toggleFavorite(String id, bool isFavorite) async {
    final db = await _dbHelper.database;
    await db.update(
      'locations',
      {'is_favorite': isFavorite ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
