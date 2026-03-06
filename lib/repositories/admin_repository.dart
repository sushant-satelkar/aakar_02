import 'dart:developer' as developer;
import '../database/database_helper.dart';
import '../models/emotion_log_model.dart';
import '../models/user_model.dart';

/// 🛡️ AdminRepository — Repository for all admin-only data operations
///
/// Delegates all DB calls to [DatabaseHelper].
/// UI and service layers must NOT call DatabaseHelper directly for admin ops.
class AdminRepository {
  final DatabaseHelper _db;

  AdminRepository({DatabaseHelper? db}) : _db = db ?? DatabaseHelper.instance;

  // ─── Users ──────────────────────────────────────────────────────────────────

  /// Returns all non-admin registered users, newest first.
  Future<List<UserModel>> getAllUsers() async {
    try {
      final rows = await _db.getAllUsers();
      return rows.map((r) => UserModel.fromDbMap(r)).toList();
    } catch (e) {
      developer.log('❌ AdminRepo.getAllUsers: $e', name: 'AdminRepository');
      return [];
    }
  }

  /// Deletes a user by [id].
  ///
  /// Throws [Exception] if the caller tries to delete an admin account.
  Future<void> deleteUser(int id) async {
    // Safeguard: never delete the admin account
    try {
      final row = await _db.getUserById(id);
      if (row == null) throw Exception('User not found');
      if ((row['role'] as String?) == 'admin') {
        throw Exception('Cannot delete admin account');
      }
      await _db.deleteUserById(id);
      developer.log('✅ AdminRepo.deleteUser: id=$id', name: 'AdminRepository');
    } catch (e) {
      developer.log('❌ AdminRepo.deleteUser: $e', name: 'AdminRepository');
      rethrow;
    }
  }

  /// Returns a map of role → user count for non-admin users.
  ///
  /// Keys present: 'child', 'parent', 'teacher', 'therapist'
  /// (missing keys mean 0 users for that role).
  Future<Map<String, int>> getUserCountByRole() async {
    try {
      return await _db.getUserCountByRole();
    } catch (e) {
      developer.log(
          '❌ AdminRepo.getUserCountByRole: $e', name: 'AdminRepository');
      return {};
    }
  }

  // ─── Emotion Logs ────────────────────────────────────────────────────────────

  /// Total number of emotion detection events recorded.
  Future<int> getTotalEmotionLogs() async {
    try {
      return await _db.getTotalEmotionLogs();
    } catch (e) {
      developer.log(
          '❌ AdminRepo.getTotalEmotionLogs: $e', name: 'AdminRepository');
      return 0;
    }
  }

  /// All emotion logs, newest first.
  Future<List<EmotionLog>> getAllEmotionLogs() async {
    try {
      final rows = await _db.getAllEmotionLogs();
      return rows.map((r) => EmotionLog.fromDbMap(r)).toList();
    } catch (e) {
      developer.log(
          '❌ AdminRepo.getAllEmotionLogs: $e', name: 'AdminRepository');
      return [];
    }
  }

  /// Emotion logs filtered to a specific [userId].
  Future<List<EmotionLog>> getEmotionLogsByUser(int userId) async {
    try {
      final rows = await _db.getEmotionLogsByUser(userId);
      return rows.map((r) => EmotionLog.fromDbMap(r)).toList();
    } catch (e) {
      developer.log(
          '❌ AdminRepo.getEmotionLogsByUser: $e', name: 'AdminRepository');
      return [];
    }
  }
}
