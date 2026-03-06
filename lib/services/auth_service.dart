import 'dart:developer' as developer;
import 'package:hive_flutter/hive_flutter.dart';
import '../models/user_model.dart';
import '../repositories/user_repository.dart';

/// 🔐 AuthService — orchestrates authentication using Repository Pattern
///
/// Responsibilities:
///   • Delegates all DB operations to [UserRepository]
///   • Manages persistent login session via Hive
///
/// Does NOT contain any direct SQL code.
class AuthService {
  final UserRepository _userRepo;

  static const String _sessionBoxName = 'aakar_session';
  static const String _sessionKey = 'logged_in_user_id';

  AuthService({UserRepository? userRepository})
      : _userRepo = userRepository ?? UserRepository();

  // ─── User Registration ─────────────────────────────────────────────────────

  /// Registers a new user and persists their session.
  ///
  /// Delegates validation, hashing, and DB insertion to [UserRepository].
  /// Throws a descriptive [Exception] on any failure.
  Future<void> registerUser({
    required String fullName,
    required String email,
    required String password,
    required String role,
  }) async {
    final id = await _userRepo.createUser(
      name: fullName.trim(),
      email: email.toLowerCase().trim(),
      password: password,
      role: role.toLowerCase().trim(),
    );

    // Persist session after successful registration
    await _saveSession(id);

    developer.log(
        '🎉 Registration complete — userId=$id', name: 'AuthService');
  }

  // ─── Login ─────────────────────────────────────────────────────────────────

  /// Authenticates the user by email + password.
  ///
  /// Returns a [UserModel] on success, or `null` on wrong credentials.
  Future<UserModel?> loginUser({
    required String email,
    required String password,
  }) async {
    final user = await _userRepo.loginUser(
      email.toLowerCase().trim(),
      password,
    );

    if (user != null) {
      await _saveSession(user.id!);
      developer.log(
          '🔓 Session saved — userId=${user.id}', name: 'AuthService');
    }

    return user;
  }

  // ─── Session Management ────────────────────────────────────────────────────

  /// Retrieves the currently logged-in user from the persisted session.
  /// Returns `null` if no session exists or the user record is missing.
  Future<UserModel?> getCurrentUser() async {
    final userId = await _getSessionUserId();
    if (userId == null) return null;
    return await _userRepo.getUserById(userId);
  }

  /// Clears the persisted session (logout).
  Future<void> clearSession() async {
    final box = await Hive.openBox(_sessionBoxName);
    await box.delete(_sessionKey);
    developer.log('🚪 Session cleared', name: 'AuthService');
  }

  // ─── Private Helpers ───────────────────────────────────────────────────────

  Future<void> _saveSession(int userId) async {
    final box = await Hive.openBox(_sessionBoxName);
    await box.put(_sessionKey, userId);
  }

  Future<int?> _getSessionUserId() async {
    final box = await Hive.openBox(_sessionBoxName);
    return box.get(_sessionKey) as int?;
  }
}
