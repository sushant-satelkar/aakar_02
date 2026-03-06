import 'dart:developer' as developer;
import '../database/database_helper.dart';
import '../models/game_progress_model.dart';

/// 🎮 GameRepository — stores and retrieves game progress from SQLite
///
/// All DB calls delegate to [DatabaseHelper].
/// UI layers must NOT call DatabaseHelper directly for game progress ops.
class GameRepository {
  final DatabaseHelper _db;

  GameRepository({DatabaseHelper? db}) : _db = db ?? DatabaseHelper.instance;

  // ─── Save Progress ───────────────────────────────────────────────────────────

  /// Saves a completed game session to SQLite.
  /// Returns the auto-generated row id.
  Future<int> saveGameProgress(GameProgress progress) async {
    try {
      final db = await _db.database;
      final id = await db.insert(
        DatabaseHelper.gameProgressTable,
        progress.toMap(),
      );
      developer.log(
          '✅ GameRepo.saveProgress: game=${progress.gameName} score=${progress.score}',
          name: 'GameRepository');
      return id;
    } catch (e) {
      developer.log('❌ GameRepo.saveProgress: $e', name: 'GameRepository');
      rethrow;
    }
  }

  // ─── Fetch Progress ──────────────────────────────────────────────────────────

  /// Returns all game progress records for a specific [userId], newest first.
  Future<List<GameProgress>> getProgressByUser(int userId) async {
    try {
      final db = await _db.database;
      final rows = await db.query(
        DatabaseHelper.gameProgressTable,
        where: 'user_id = ?',
        whereArgs: [userId],
        orderBy: 'created_at DESC',
      );
      return rows.map((r) => GameProgress.fromDbMap(r)).toList();
    } catch (e) {
      developer.log('❌ GameRepo.getProgressByUser: $e', name: 'GameRepository');
      return [];
    }
  }

  /// Returns all progress records filtered by [level] ('basic' or 'advance').
  Future<List<GameProgress>> getProgressByLevel(int userId, String level) async {
    try {
      final db = await _db.database;
      final rows = await db.query(
        DatabaseHelper.gameProgressTable,
        where: 'user_id = ? AND level = ?',
        whereArgs: [userId, level],
        orderBy: 'created_at DESC',
      );
      return rows.map((r) => GameProgress.fromDbMap(r)).toList();
    } catch (e) {
      developer.log('❌ GameRepo.getProgressByLevel: $e', name: 'GameRepository');
      return [];
    }
  }

  /// Total XP earned by a user across all games.
  Future<int> getTotalScore(int userId) async {
    try {
      final db = await _db.database;
      final result = await db.rawQuery(
        'SELECT SUM(score) as total FROM ${DatabaseHelper.gameProgressTable} WHERE user_id = ?',
        [userId],
      );
      return (result.first['total'] as int?) ?? 0;
    } catch (e) {
      developer.log('❌ GameRepo.getTotalScore: $e', name: 'GameRepository');
      return 0;
    }
  }
}
