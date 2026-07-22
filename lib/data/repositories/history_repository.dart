import 'package:sqflite/sqflite.dart';
import '../../core/database/db_helper.dart';
import '../../domain/models/movement_history_model.dart';

class HistoryRepository {
  final DBHelper _dbHelper = DBHelper.instance;

  Future<List<MovementHistoryModel>> getHistoryForItem(String itemId) async {
    final db = await _dbHelper.database;
    final result = await db.query(
      'movement_history',
      where: 'item_id = ?',
      whereArgs: [itemId],
      orderBy: 'moved_at DESC',
    );

    return result.map((map) => MovementHistoryModel.fromMap(map)).toList();
  }

  Future<void> insertHistoryRecord(MovementHistoryModel history) async {
    final db = await _dbHelper.database;
    await db.insert(
      'movement_history',
      history.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
}
