/// 🎮 GameProgress — stores a single game completion event in SQLite
///
/// Maps to the `game_progress` table:
///   id, user_id, game_name, level, score, accuracy, completion_time, created_at
class GameProgress {
  final int? id;
  final int userId;
  final String gameName;
  final String level;       // 'basic' | 'advance'
  final int score;
  final double accuracy;    // 0.0 – 100.0
  final int completionTime; // seconds
  final DateTime createdAt;

  const GameProgress({
    this.id,
    required this.userId,
    required this.gameName,
    required this.level,
    required this.score,
    required this.accuracy,
    required this.completionTime,
    required this.createdAt,
  });

  // ─── Serialisation ──────────────────────────────────────────────────────────

  factory GameProgress.fromDbMap(Map<String, dynamic> map) {
    return GameProgress(
      id: map['id'] as int?,
      userId: (map['user_id'] ?? 0) as int,
      gameName: (map['game_name'] ?? '') as String,
      level: (map['level'] ?? 'basic') as String,
      score: (map['score'] ?? 0) as int,
      accuracy: _parseDouble(map['accuracy']),
      completionTime: (map['completion_time'] ?? 0) as int,
      createdAt: _parseDate(map['created_at']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'user_id': userId,
      'game_name': gameName,
      'level': level,
      'score': score,
      'accuracy': accuracy,
      'completion_time': completionTime,
      'created_at': createdAt.toIso8601String(),
    };
  }

  static double _parseDouble(dynamic v) {
    if (v == null) return 0.0;
    if (v is double) return v;
    if (v is int) return v.toDouble();
    return double.tryParse(v.toString()) ?? 0.0;
  }

  static DateTime _parseDate(dynamic v) {
    if (v == null) return DateTime.now();
    if (v is String) return DateTime.tryParse(v) ?? DateTime.now();
    return DateTime.now();
  }

  /// Whether accuracy qualifies for the bonus reward (>90%).
  bool get hasAccuracyBonus => accuracy > 90.0;

  @override
  String toString() =>
      'GameProgress(game=$gameName, level=$level, score=$score, accuracy=$accuracy)';
}
