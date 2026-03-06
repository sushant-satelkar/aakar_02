import 'dart:developer' as developer;
import 'package:bcrypt/bcrypt.dart';
import '../database/database_helper.dart';
import '../models/user_model.dart';

/// 📦 UserRepository — Repository Pattern for user data operations
///
/// Sits between the service/auth layer and the DatabaseHelper.
/// Handles all business logic around user creation and authentication:
///   - Input validation
///   - Password hashing (BCrypt)
///   - Parameterized DB queries via DatabaseHelper
///
/// UI layer and AuthService must NEVER use DatabaseHelper directly.
class UserRepository {
  final DatabaseHelper _db;

  UserRepository({DatabaseHelper? db})
      : _db = db ?? DatabaseHelper.instance;

  // ─── Create User (Sign Up) ─────────────────────────────────────────────────

  /// Registers a new user in SQLite.
  ///
  /// - Validates that all fields are non-empty and email is unique.
  /// - Hashes the password with BCrypt before storing.
  /// - Returns the new user's auto-generated [id] on success.
  /// - Throws a descriptive [Exception] on any failure.
  Future<int> createUser({
    required String name,
    required String email,
    required String password,
    required String role,
  }) async {
    // ── Field Validation ──
    if (name.trim().isEmpty) throw Exception('Full name is required');
    if (email.trim().isEmpty) throw Exception('Email is required');
    if (!_isValidEmail(email)) throw Exception('Enter a valid email address');
    if (password.isEmpty) throw Exception('Password is required');

    final pwError = _validatePassword(password);
    if (pwError != null) throw Exception(pwError);

    final normalizedRole = role.toLowerCase().trim();
    final allowedRoles = ['child', 'parent', 'teacher', 'therapist'];
    if (!allowedRoles.contains(normalizedRole)) {
      throw Exception('Invalid role selected');
    }

    // ── Duplicate Email Check ──
    if (await _db.emailExists(email)) {
      throw Exception('Email already registered');
    }

    // ── Hash Password ──
    final hashedPassword = _hashPassword(password);

    // ── Insert into SQLite ──
    try {
      final id = await _db.insertUser({
        'name': name.trim(),
        'email': email.toLowerCase().trim(),
        'password': hashedPassword,
        'role': normalizedRole,
        'created_at': DateTime.now().toIso8601String(),
      });

      developer.log(
          '✅ User created: id=$id email=${email.toLowerCase().trim()} role=$normalizedRole',
          name: 'UserRepository');
      return id;
    } catch (e) {
      developer.log('❌ createUser error: $e', name: 'UserRepository');
      // Convert UNIQUE constraint errors to a friendly message
      if (e.toString().contains('UNIQUE constraint failed')) {
        throw Exception('Email already registered');
      }
      rethrow;
    }
  }

  // ─── Login User ────────────────────────────────────────────────────────────

  /// Authenticates a user by [email] and [password].
  ///
  /// - Fetches the user row by email.
  /// - Uses [BCrypt.checkpw] to verify the password against the stored hash.
  /// - Returns a [UserModel] on success, or `null` on wrong credentials.
  Future<UserModel?> loginUser(String email, String password) async {
    if (email.trim().isEmpty || password.isEmpty) return null;

    try {
      final row = await _db.getUserByEmail(email);
      if (row == null) {
        developer.log('⚠️ Login: email not found', name: 'UserRepository');
        return null;
      }

      final storedHash = row['password'] as String;
      final passwordMatches = BCrypt.checkpw(password, storedHash);

      if (!passwordMatches) {
        developer.log('⚠️ Login: wrong password', name: 'UserRepository');
        return null;
      }

      final user = UserModel.fromDbMap(row);
      developer.log(
          '✅ Login success: id=${user.id} role=${user.role}',
          name: 'UserRepository');
      return user;
    } catch (e) {
      developer.log('❌ loginUser error: $e', name: 'UserRepository');
      return null;
    }
  }

  // ─── Fetch by ID ───────────────────────────────────────────────────────────

  /// Returns a [UserModel] for the given [id], or `null` if not found.
  Future<UserModel?> getUserById(int id) async {
    try {
      final row = await _db.getUserById(id);
      if (row == null) return null;
      return UserModel.fromDbMap(row);
    } catch (e) {
      developer.log('❌ getUserById error: $e', name: 'UserRepository');
      return null;
    }
  }

  // ─── Private Helpers ───────────────────────────────────────────────────────

  /// BCrypt-hashes the given [password].
  String _hashPassword(String password) {
    final salt = BCrypt.gensalt();
    return BCrypt.hashpw(password, salt);
  }

  /// Returns `null` if the password meets requirements, else an error string.
  String? _validatePassword(String password) {
    if (password.length < 8) return 'Password must be at least 8 characters';
    if (!password.contains(RegExp(r'[A-Z]'))) {
      return 'Password must contain at least 1 uppercase letter';
    }
    if (!password.contains(RegExp(r'[0-9]'))) {
      return 'Password must contain at least 1 number';
    }
    return null;
  }

  bool _isValidEmail(String email) =>
      RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(email);
}
