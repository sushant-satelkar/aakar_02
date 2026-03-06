import 'dart:developer' as developer;
import 'package:bcrypt/bcrypt.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

/// 🗄️ DatabaseHelper — Singleton SQLite manager for AAKAR app
///
/// Provides low-level async access to `app_database.db`.
/// All SQL operations use parameterized queries to prevent injection.
/// The database is stored in the app's documents directory via path_provider.
class DatabaseHelper {
  // ─── Singleton Setup ────────────────────────────────────────────────────────

  DatabaseHelper._internal();
  static final DatabaseHelper instance = DatabaseHelper._internal();
  factory DatabaseHelper() => instance;

  static Database? _database;

  // ─── Constants ──────────────────────────────────────────────────────────────

  static const String dbName = 'app_database.db';
  static const int dbVersion = 5; // v5: teacher module tables
  static const String usersTable = 'users';
  static const String emotionLogsTable = 'emotion_logs';
  static const String gameProgressTable = 'game_progress';
  // ── Therapy module tables (v3) ──────────────────────────────────────────────
  static const String therapyChildrenTable = 'therapy_children';
  static const String therapySessionsTable = 'therapy_sessions';
  static const String therapyGoalsTable = 'therapy_goals';
  static const String parentMessagesTable = 'parent_messages';
  // ── Parent module tables (v4) ────────────────────────────────────────────────
  static const String savedVideosTable = 'saved_videos';
  static const String watchHistoryTable = 'watch_history';
  static const String parentRepliesTable = 'parent_replies';
  // ── Teacher module tables (v5) ───────────────────────────────────────────────
  static const String teacherStudentMappingTable = 'teacher_student_mapping';
  static const String behaviorTriggerLogsTable = 'behavior_trigger_logs';
  static const String teacherNotesTable = 'teacher_notes';

  // Admin credentials (seeded on first launch)
  static const String _adminEmail = 'admin@app.com';
  static const String _adminPassword = 'admin@123';
  static const String _adminName = 'System Admin';

  // ─── Database Access ────────────────────────────────────────────────────────

  /// Returns the open [Database], initialising it on first call.
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  /// Initialises the SQLite database at the app-documents path.
  Future<Database> _initDatabase() async {
    try {
      final docsDir = await getApplicationDocumentsDirectory();
      final dbPath = p.join(docsDir.path, dbName);

      developer.log('📂 DB path: $dbPath', name: 'DatabaseHelper');

      return await openDatabase(
        dbPath,
        version: dbVersion,
        onCreate: _onCreate,
        onUpgrade: _onUpgrade,
      );
    } catch (e) {
      developer.log('❌ DB init error: $e', name: 'DatabaseHelper');
      rethrow;
    }
  }

  // ─── Schema Creation ────────────────────────────────────────────────────────

  /// Called once when the database is first created on the device.
  Future<void> _onCreate(Database db, int version) async {
    await _createUsersTable(db);
    await _createEmotionLogsTable(db);
    await _createGameProgressTable(db);
    await _createTherapyTables(db);
    await _createParentTables(db);
    await _createTeacherTables(db);
    await _seedAdminUser(db);
    await _seedSampleChildren(db);
    developer.log('✅ Tables created + admin seeded', name: 'DatabaseHelper');
  }

  /// Called when the database version increases (v1 → v2).
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    developer.log(
        '⬆️ DB upgrade: v$oldVersion → v$newVersion', name: 'DatabaseHelper');

    if (oldVersion < 2) {
      await db.execute(
          'ALTER TABLE $usersTable RENAME TO ${usersTable}_old');
      await _createUsersTable(db);
      await db.execute('''
        INSERT INTO $usersTable (id, name, email, password, role, created_at)
        SELECT id, name, email, password, role, created_at
        FROM ${usersTable}_old
      ''');
      await db.execute('DROP TABLE IF EXISTS ${usersTable}_old');
      await _createEmotionLogsTable(db);
      await _createGameProgressTable(db);
      await _seedAdminUser(db);
      developer.log('✅ v1→v2 migration done', name: 'DatabaseHelper');
    }
    if (oldVersion < 3) {
      await _createTherapyTables(db);
      await _seedSampleChildren(db);
      developer.log('✅ v2→v3 migration done', name: 'DatabaseHelper');
    }
    if (oldVersion < 4) {
      await _createParentTables(db);
      developer.log('✅ v3→v4 migration done', name: 'DatabaseHelper');
    }
    if (oldVersion < 5) {
      await _createTeacherTables(db);
      developer.log('✅ v4→v5 migration done', name: 'DatabaseHelper');
    }
  }

  /// Creates the `users` table — includes 'admin' in the role constraint.
  Future<void> _createUsersTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS $usersTable (
        id         INTEGER PRIMARY KEY AUTOINCREMENT,
        name       TEXT    NOT NULL,
        email      TEXT    UNIQUE NOT NULL,
        password   TEXT    NOT NULL,
        role       TEXT    NOT NULL
                           CHECK(role IN ('child','parent','teacher','therapist','admin')),
        created_at TEXT    NOT NULL DEFAULT CURRENT_TIMESTAMP
      )
    ''');
  }

  /// Creates the `emotion_logs` table for admin monitoring.
  Future<void> _createEmotionLogsTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS $emotionLogsTable (
        id         INTEGER PRIMARY KEY AUTOINCREMENT,
        child_id   INTEGER NOT NULL,
        child_name TEXT    NOT NULL,
        emotion    TEXT    NOT NULL,
        confidence REAL    NOT NULL DEFAULT 0.0,
        timestamp  TEXT    NOT NULL DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (child_id) REFERENCES $usersTable(id) ON DELETE CASCADE
      )
    ''');
  }

  /// Creates the `game_progress` table for tracking game sessions.
  Future<void> _createGameProgressTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS $gameProgressTable (
        id              INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id         INTEGER NOT NULL,
        game_name       TEXT    NOT NULL,
        level           TEXT    NOT NULL CHECK(level IN ('basic','advance')),
        score           INTEGER NOT NULL DEFAULT 0,
        accuracy        REAL    NOT NULL DEFAULT 0.0,
        completion_time INTEGER NOT NULL DEFAULT 0,
        created_at      TEXT    NOT NULL DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (user_id) REFERENCES $usersTable(id) ON DELETE CASCADE
      )
    ''');
  }

  /// Seeds the admin account if no admin exists yet.
  Future<void> _seedAdminUser(Database db) async {
    final existing = await db.query(
      usersTable,
      where: 'role = ?',
      whereArgs: ['admin'],
      limit: 1,
    );
    if (existing.isNotEmpty) {
      developer.log('ℹ️ Admin already exists — skip seed', name: 'DatabaseHelper');
      return;
    }

    final salt = BCrypt.gensalt();
    final hashedPassword = BCrypt.hashpw(_adminPassword, salt);

    await db.insert(usersTable, {
      'name': _adminName,
      'email': _adminEmail,
      'password': hashedPassword,
      'role': 'admin',
      'created_at': DateTime.now().toIso8601String(),
    });
    developer.log('✅ Admin account seeded: $_adminEmail', name: 'DatabaseHelper');
  }

  // ─── Therapy Tables (v3) ─────────────────────────────────────────────────────

  Future<void> _createTherapyTables(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS $therapyChildrenTable (
        id              INTEGER PRIMARY KEY AUTOINCREMENT,
        name            TEXT    NOT NULL,
        age             INTEGER NOT NULL DEFAULT 0,
        parent_contact  TEXT    NOT NULL DEFAULT '',
        start_date      TEXT    NOT NULL DEFAULT CURRENT_DATE,
        accuracy        REAL    NOT NULL DEFAULT 0.0,
        progress        TEXT    NOT NULL DEFAULT 'Moderate'
      )
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS $therapySessionsTable (
        id         INTEGER PRIMARY KEY AUTOINCREMENT,
        child_id   INTEGER NOT NULL,
        activity   TEXT    NOT NULL,
        accuracy   REAL    NOT NULL DEFAULT 0.0,
        notes      TEXT    NOT NULL DEFAULT '',
        date       TEXT    NOT NULL DEFAULT CURRENT_DATE,
        FOREIGN KEY (child_id) REFERENCES $therapyChildrenTable(id) ON DELETE CASCADE
      )
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS $therapyGoalsTable (
        id          INTEGER PRIMARY KEY AUTOINCREMENT,
        child_id    INTEGER NOT NULL,
        goal_name   TEXT    NOT NULL,
        target_pct  REAL    NOT NULL DEFAULT 90.0,
        current_pct REAL    NOT NULL DEFAULT 0.0,
        completed   INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (child_id) REFERENCES $therapyChildrenTable(id) ON DELETE CASCADE
      )
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS $parentMessagesTable (
        id        INTEGER PRIMARY KEY AUTOINCREMENT,
        child_id  INTEGER NOT NULL,
        message   TEXT    NOT NULL,
        sent_date TEXT    NOT NULL DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (child_id) REFERENCES $therapyChildrenTable(id) ON DELETE CASCADE
      )
    ''');
  }

  Future<void> _seedSampleChildren(Database db) async {
    final existing = await db.query(therapyChildrenTable, limit: 1);
    if (existing.isNotEmpty) return;
    final now = DateTime.now().toIso8601String().substring(0, 10);
    final children = [
      {'name': 'Aarav', 'age': 7, 'parent_contact': '+91-9876543210', 'start_date': now, 'accuracy': 68.0, 'progress': 'Moderate'},
      {'name': 'Meera', 'age': 6, 'parent_contact': '+91-9812345678', 'start_date': now, 'accuracy': 75.0, 'progress': 'Good'},
      {'name': 'Rohan', 'age': 9, 'parent_contact': '+91-9898765432', 'start_date': now, 'accuracy': 54.0, 'progress': 'Needs Attention'},
    ];
    for (final c in children) {
      final childId = await db.insert(therapyChildrenTable, c);
      // Seed 2 sessions per child
      await db.insert(therapySessionsTable, {'child_id': childId, 'activity': 'Facial emotion test', 'accuracy': (c['accuracy'] as double) - 5, 'notes': 'Initial session', 'date': now});
      await db.insert(therapySessionsTable, {'child_id': childId, 'activity': 'Voice tone exercise', 'accuracy': c['accuracy'], 'notes': 'Good progress observed', 'date': now});
      // Seed 2 goals per child
      await db.insert(therapyGoalsTable, {'child_id': childId, 'goal_name': 'Recognize Happy', 'target_pct': 90.0, 'current_pct': (c['accuracy'] as double) - 5, 'completed': 0});
      await db.insert(therapyGoalsTable, {'child_id': childId, 'goal_name': 'Recognize Sad', 'target_pct': 70.0, 'current_pct': (c['accuracy'] as double) - 20, 'completed': 0});
    }
    developer.log('✅ Sample therapy children seeded', name: 'DatabaseHelper');
  }

  // ── Therapy Children CRUD ────────────────────────────────────────────────────

  Future<List<Map<String, dynamic>>> getAllTherapyChildren() async {
    final db = await database;
    return await db.query(therapyChildrenTable, orderBy: 'name ASC');
  }

  Future<Map<String, dynamic>?> getTherapyChildById(int id) async {
    final db = await database;
    final r = await db.query(therapyChildrenTable, where: 'id = ?', whereArgs: [id], limit: 1);
    return r.isEmpty ? null : r.first;
  }

  Future<int> insertTherapyChild(Map<String, dynamic> data) async {
    final db = await database;
    return await db.insert(therapyChildrenTable, data);
  }

  Future<int> updateTherapyChild(int id, Map<String, dynamic> data) async {
    final db = await database;
    return await db.update(therapyChildrenTable, data, where: 'id = ?', whereArgs: [id]);
  }

  // ── Therapy Sessions CRUD ────────────────────────────────────────────────────

  Future<List<Map<String, dynamic>>> getSessionsByChild(int childId) async {
    final db = await database;
    return await db.query(therapySessionsTable, where: 'child_id = ?', whereArgs: [childId], orderBy: 'date DESC');
  }

  Future<int> insertSession(Map<String, dynamic> data) async {
    final db = await database;
    return await db.insert(therapySessionsTable, data);
  }

  Future<int> updateSession(int id, Map<String, dynamic> data) async {
    final db = await database;
    return await db.update(therapySessionsTable, data, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteSession(int id) async {
    final db = await database;
    return await db.delete(therapySessionsTable, where: 'id = ?', whereArgs: [id]);
  }

  // ── Therapy Goals CRUD ───────────────────────────────────────────────────────

  Future<List<Map<String, dynamic>>> getGoalsByChild(int childId) async {
    final db = await database;
    return await db.query(therapyGoalsTable, where: 'child_id = ?', whereArgs: [childId], orderBy: 'id ASC');
  }

  Future<int> insertGoal(Map<String, dynamic> data) async {
    final db = await database;
    return await db.insert(therapyGoalsTable, data);
  }

  Future<int> updateGoal(int id, Map<String, dynamic> data) async {
    final db = await database;
    return await db.update(therapyGoalsTable, data, where: 'id = ?', whereArgs: [id]);
  }

  // ── Parent Messages CRUD ─────────────────────────────────────────────────────

  Future<List<Map<String, dynamic>>> getMessagesByChild(int childId) async {
    final db = await database;
    return await db.query(parentMessagesTable, where: 'child_id = ?', whereArgs: [childId], orderBy: 'sent_date DESC');
  }

  Future<int> insertParentMessage(Map<String, dynamic> data) async {
    final db = await database;
    return await db.insert(parentMessagesTable, data);
  }

  /// Inserts a user row. Throws on duplicate email (UNIQUE constraint).
  Future<int> insertUser(Map<String, dynamic> userData) async {
    final db = await database;
    return await db.insert(
      usersTable,
      userData,
      conflictAlgorithm: ConflictAlgorithm.fail,
    );
  }

  /// Fetches a single user row by [email] (case-insensitive), or null.
  Future<Map<String, dynamic>?> getUserByEmail(String email) async {
    final db = await database;
    final results = await db.query(
      usersTable,
      where: 'LOWER(email) = ?',
      whereArgs: [email.toLowerCase().trim()],
      limit: 1,
    );
    return results.isEmpty ? null : results.first;
  }

  /// Fetches a single user row by [id], or null.
  Future<Map<String, dynamic>?> getUserById(int id) async {
    final db = await database;
    final results = await db.query(
      usersTable,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return results.isEmpty ? null : results.first;
  }

  /// Returns true if [email] is already registered.
  Future<bool> emailExists(String email) async {
    final row = await getUserByEmail(email);
    return row != null;
  }

  // ─── Admin Queries — Users ───────────────────────────────────────────────────

  /// Returns all non-admin users, newest first.
  Future<List<Map<String, dynamic>>> getAllUsers() async {
    final db = await database;
    return await db.query(
      usersTable,
      where: 'role != ?',
      whereArgs: ['admin'],
      orderBy: 'created_at DESC',
    );
  }

  /// Deletes a user by [id]. Returns number of rows affected.
  Future<int> deleteUserById(int id) async {
    final db = await database;
    return await db.delete(
      usersTable,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Returns a map of role → count for non-admin users.
  Future<Map<String, int>> getUserCountByRole() async {
    final db = await database;
    final results = await db.rawQuery('''
      SELECT role, COUNT(*) as count
      FROM $usersTable
      WHERE role != 'admin'
      GROUP BY role
    ''');
    final Map<String, int> counts = {};
    for (final row in results) {
      counts[row['role'] as String] = (row['count'] as int?) ?? 0;
    }
    return counts;
  }

  // ─── Admin Queries — Emotion Logs ────────────────────────────────────────────

  /// Returns total number of emotion log entries (0 if table is empty).
  Future<int> getTotalEmotionLogs() async {
    try {
      final db = await database;
      final result = await db.rawQuery(
          'SELECT COUNT(*) as count FROM $emotionLogsTable');
      return (result.first['count'] as int?) ?? 0;
    } catch (e) {
      developer.log('⚠️ getTotalEmotionLogs: $e', name: 'DatabaseHelper');
      return 0;
    }
  }

  /// Returns all emotion logs in reverse chronological order.
  Future<List<Map<String, dynamic>>> getAllEmotionLogs() async {
    try {
      final db = await database;
      return await db.query(
        emotionLogsTable,
        orderBy: 'timestamp DESC',
      );
    } catch (e) {
      developer.log('⚠️ getAllEmotionLogs: $e', name: 'DatabaseHelper');
      return [];
    }
  }

  /// Returns emotion logs for a specific [userId].
  Future<List<Map<String, dynamic>>> getEmotionLogsByUser(int userId) async {
    try {
      final db = await database;
      return await db.query(
        emotionLogsTable,
        where: 'child_id = ?',
        whereArgs: [userId],
        orderBy: 'timestamp DESC',
      );
    } catch (e) {
      developer.log('⚠️ getEmotionLogsByUser: $e', name: 'DatabaseHelper');
      return [];
    }
  }

  /// Inserts an emotion log row (used by detection pipeline).
  Future<int> insertEmotionLog(Map<String, dynamic> logData) async {
    final db = await database;
    return await db.insert(emotionLogsTable, logData);
  }

  // ─── Lifecycle ──────────────────────────────────────────────────────────────

  /// Closes the database connection. Call during app teardown if needed.
  Future<void> close() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }

  // ─── Users by Role ───────────────────────────────────────────────────────────

  /// Returns all users with [role] (e.g. 'child'), ordered by name.
  Future<List<Map<String, dynamic>>> getUsersByRole(String role) async {
    try {
      final db = await database;
      return await db.query(
        usersTable,
        where: 'role = ?',
        whereArgs: [role],
        orderBy: 'name ASC',
      );
    } catch (e) {
      developer.log('⚠️ getUsersByRole: $e', name: 'DatabaseHelper');
      return [];
    }
  }

  // ── Parent Module Tables (v4) ─────────────────────────────────────────────

  Future<void> _createParentTables(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS $savedVideosTable (
        id           INTEGER PRIMARY KEY AUTOINCREMENT,
        video_id     TEXT    NOT NULL UNIQUE,
        title        TEXT    NOT NULL,
        category     TEXT    NOT NULL DEFAULT '',
        youtube_url  TEXT    NOT NULL DEFAULT '',
        saved_date   TEXT    NOT NULL DEFAULT CURRENT_TIMESTAMP
      )
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS $watchHistoryTable (
        id           INTEGER PRIMARY KEY AUTOINCREMENT,
        video_id     TEXT    NOT NULL,
        title        TEXT    NOT NULL,
        watched_date TEXT    NOT NULL DEFAULT CURRENT_TIMESTAMP
      )
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS $parentRepliesTable (
        id         INTEGER PRIMARY KEY AUTOINCREMENT,
        child_id   INTEGER NOT NULL DEFAULT 0,
        message    TEXT    NOT NULL,
        sent_date  TEXT    NOT NULL DEFAULT CURRENT_TIMESTAMP
      )
    ''');
  }

  // ── Saved Videos ─────────────────────────────────────────────────────────

  Future<List<Map<String, dynamic>>> getSavedVideos() async {
    final db = await database;
    return await db.query(savedVideosTable, orderBy: 'saved_date DESC');
  }

  Future<bool> isVideoSaved(String videoId) async {
    final db = await database;
    final r = await db.query(savedVideosTable,
        where: 'video_id = ?', whereArgs: [videoId], limit: 1);
    return r.isNotEmpty;
  }

  Future<void> toggleSaveVideo(Map<String, String> video) async {
    final db = await database;
    final saved = await isVideoSaved(video['id']!);
    if (saved) {
      await db.delete(savedVideosTable,
          where: 'video_id = ?', whereArgs: [video['id']]);
    } else {
      await db.insert(savedVideosTable, {
        'video_id': video['id'],
        'title': video['title'],
        'category': video['category'],
        'youtube_url': 'https://www.youtube.com/watch?v=${video['id']}',
        'saved_date': DateTime.now().toIso8601String(),
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    }
  }

  // ── Watch History ─────────────────────────────────────────────────────────

  Future<void> addToWatchHistory(String videoId, String title) async {
    final db = await database;
    await db.insert(watchHistoryTable, {
      'video_id': videoId,
      'title': title,
      'watched_date': DateTime.now().toIso8601String(),
    });
  }

  // ── Parent Replies ────────────────────────────────────────────────────────

  Future<List<Map<String, dynamic>>> getAllParentMessages() async {
    final db = await database;
    return await db.query(parentMessagesTable, orderBy: 'sent_date ASC');
  }

  Future<List<Map<String, dynamic>>> getAllParentReplies() async {
    final db = await database;
    return await db.query(parentRepliesTable, orderBy: 'sent_date ASC');
  }

  Future<void> insertParentReply(String message) async {
    final db = await database;
    await db.insert(parentRepliesTable, {
      'child_id': 0,
      'message': message,
      'sent_date': DateTime.now().toIso8601String(),
    });
  }

  // ── Teacher Module Tables (v5) ────────────────────────────────────────────

  Future<void> _createTeacherTables(Database db) async {
    // Maps teachers to their assigned students (child users)
    await db.execute('''
      CREATE TABLE IF NOT EXISTS $teacherStudentMappingTable (
        id         INTEGER PRIMARY KEY AUTOINCREMENT,
        teacher_id INTEGER NOT NULL,
        student_id INTEGER NOT NULL,
        assigned_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
        UNIQUE(teacher_id, student_id)
      )
    ''');
    // Behavior trigger logs recorded by teachers
    await db.execute('''
      CREATE TABLE IF NOT EXISTS $behaviorTriggerLogsTable (
        id           INTEGER PRIMARY KEY AUTOINCREMENT,
        teacher_id   INTEGER NOT NULL,
        student_id   INTEGER NOT NULL,
        student_name TEXT    NOT NULL DEFAULT '',
        trigger_type TEXT    NOT NULL,
        reaction     TEXT    NOT NULL DEFAULT '',
        duration_min INTEGER NOT NULL DEFAULT 0,
        notes        TEXT    NOT NULL DEFAULT '',
        timestamp    TEXT    NOT NULL DEFAULT CURRENT_TIMESTAMP
      )
    ''');
    // Session notes written by teachers
    await db.execute('''
      CREATE TABLE IF NOT EXISTS $teacherNotesTable (
        id           INTEGER PRIMARY KEY AUTOINCREMENT,
        teacher_id   INTEGER NOT NULL,
        student_id   INTEGER NOT NULL,
        student_name TEXT    NOT NULL DEFAULT '',
        note         TEXT    NOT NULL,
        created_at   TEXT    NOT NULL DEFAULT CURRENT_TIMESTAMP
      )
    ''');
  }

  // ── Teacher-Student Mapping ───────────────────────────────────────────────

  Future<List<Map<String, dynamic>>> getStudentsByTeacher(int teacherId) async {
    try {
      final db = await database;
      // Join mapping table with users to get actual student records
      final results = await db.rawQuery('''
        SELECT u.id, u.name, u.email, u.created_at
        FROM $usersTable u
        INNER JOIN $teacherStudentMappingTable m ON u.id = m.student_id
        WHERE m.teacher_id = ? AND u.role = 'child'
        ORDER BY u.name ASC
      ''', [teacherId]);
      return results;
    } catch (e) {
      developer.log('⚠️ getStudentsByTeacher: $e', name: 'DatabaseHelper');
      return [];
    }
  }

  Future<void> assignStudentToTeacher(int teacherId, int studentId) async {
    final db = await database;
    await db.insert(
      teacherStudentMappingTable,
      {'teacher_id': teacherId, 'student_id': studentId, 'assigned_at': DateTime.now().toIso8601String()},
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  Future<void> removeStudentFromTeacher(int teacherId, int studentId) async {
    final db = await database;
    await db.delete(
      teacherStudentMappingTable,
      where: 'teacher_id = ? AND student_id = ?',
      whereArgs: [teacherId, studentId],
    );
  }

  // ── Behavior Trigger Logs ─────────────────────────────────────────────────

  Future<int> insertBehaviorTrigger(Map<String, dynamic> data) async {
    final db = await database;
    return await db.insert(behaviorTriggerLogsTable, data);
  }

  Future<List<Map<String, dynamic>>> getTriggersByTeacher(int teacherId) async {
    try {
      final db = await database;
      return await db.query(
        behaviorTriggerLogsTable,
        where: 'teacher_id = ?',
        whereArgs: [teacherId],
        orderBy: 'timestamp DESC',
      );
    } catch (e) {
      developer.log('⚠️ getTriggersByTeacher: $e', name: 'DatabaseHelper');
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> getTriggersByStudent(int studentId) async {
    try {
      final db = await database;
      return await db.query(
        behaviorTriggerLogsTable,
        where: 'student_id = ?',
        whereArgs: [studentId],
        orderBy: 'timestamp DESC',
      );
    } catch (e) {
      developer.log('⚠️ getTriggersByStudent: $e', name: 'DatabaseHelper');
      return [];
    }
  }

  Future<int> deleteBehaviorTrigger(int id) async {
    final db = await database;
    return await db.delete(behaviorTriggerLogsTable, where: 'id = ?', whereArgs: [id]);
  }

  // ── Teacher Notes ─────────────────────────────────────────────────────────

  Future<int> insertTeacherNote(Map<String, dynamic> data) async {
    final db = await database;
    return await db.insert(teacherNotesTable, data);
  }

  Future<List<Map<String, dynamic>>> getNotesByTeacher(int teacherId) async {
    try {
      final db = await database;
      return await db.query(
        teacherNotesTable,
        where: 'teacher_id = ?',
        whereArgs: [teacherId],
        orderBy: 'created_at DESC',
      );
    } catch (e) {
      developer.log('⚠️ getNotesByTeacher: $e', name: 'DatabaseHelper');
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> getNotesByStudent(int studentId) async {
    try {
      final db = await database;
      return await db.query(
        teacherNotesTable,
        where: 'student_id = ?',
        whereArgs: [studentId],
        orderBy: 'created_at DESC',
      );
    } catch (e) {
      developer.log('⚠️ getNotesByStudent: $e', name: 'DatabaseHelper');
      return [];
    }
  }

  Future<int> deleteTeacherNote(int id) async {
    final db = await database;
    return await db.delete(teacherNotesTable, where: 'id = ?', whereArgs: [id]);
  }

  // ── Teacher Messages to Parents (reuses parentMessages table) ────────────

  Future<int> insertTeacherMessageToParent(int childId, String message) async {
    final db = await database;
    return await db.insert(parentMessagesTable, {
      'child_id': childId,
      'message': message,
      'sent_date': DateTime.now().toIso8601String(),
    });
  }
}
