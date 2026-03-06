/// 👤 User Model — represents a registered user stored in SQLite
///
/// Column mapping mirrors the `users` table in `app_database.db`:
///   id, name, email, password (hash), role, created_at
class UserModel {
  final int? id;
  final String name;        // maps to column: name
  final String email;       // maps to column: email
  final String password;    // maps to column: password (BCrypt hash)
  final String role;        // 'child' | 'parent' | 'teacher' | 'therapist'
  final DateTime createdAt; // maps to column: created_at

  const UserModel({
    this.id,
    required this.name,
    required this.email,
    required this.password,
    required this.role,
    required this.createdAt,
  });

  // ─── Serialisation ──────────────────────────────────────────────────────────

  /// Creates a [UserModel] from a SQLite row map (new schema with `name`, `password`).
  factory UserModel.fromDbMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] as int?,
      name: (map['name'] ?? map['full_name'] ?? '') as String,
      email: map['email'] as String,
      password: (map['password'] ?? map['password_hash'] ?? '') as String,
      role: map['role'] as String,
      createdAt: _parseDate(map['created_at']),
    );
  }

  /// Backward-compatible alias — maps old `full_name` / `password_hash` columns.
  factory UserModel.fromMap(Map<String, dynamic> map) =>
      UserModel.fromDbMap(map);

  /// Converts the model to a map for SQLite insertion.
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'email': email,
      'password': password,
      'role': role,
      'created_at': createdAt.toIso8601String(),
    };
  }

  // ─── Convenience Getters ────────────────────────────────────────────────────

  /// Alias so existing code that references `fullName` still compiles.
  String get fullName => name;

  /// Alias so existing code that references `passwordHash` still compiles.
  String get passwordHash => password;

  /// Returns the named route for this user's dashboard.
  String get dashboardRoute {
    switch (role) {
      case 'child':     return '/child-dashboard';
      case 'parent':    return '/parent-dashboard';
      case 'teacher':   return '/teacher-dashboard';
      case 'therapist': return '/therapist-dashboard';
      case 'admin':     return '/admin-dashboard';
      default:          return '/login';
    }
  }

  /// Human-readable label for the role.
  String get roleDisplayName {
    switch (role) {
      case 'child':     return 'Child';
      case 'parent':    return 'Parent';
      case 'teacher':   return 'Teacher';
      case 'therapist': return 'Therapist';
      case 'admin':     return 'Admin';
      default:          return role;
    }
  }

  // ─── Helper ────────────────────────────────────────────────────────────────

  static DateTime _parseDate(dynamic value) {
    if (value == null) return DateTime.now();
    if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
    return DateTime.now();
  }

  @override
  String toString() =>
      'UserModel(id=$id, name=$name, email=$email, role=$role)';
}
