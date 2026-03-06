/// 📊 EmotionLog — represents one emotion detection event stored in SQLite
///
/// Maps to the `emotion_logs` table:
///   id, child_id, child_name, emotion, confidence, timestamp
class EmotionLog {
  final int? id;
  final int childId;
  final String childName;
  final String emotion;
  final double confidence; // 0.0 – 1.0
  final DateTime timestamp;

  const EmotionLog({
    this.id,
    required this.childId,
    required this.childName,
    required this.emotion,
    required this.confidence,
    required this.timestamp,
  });

  // ─── Serialisation ──────────────────────────────────────────────────────────

  /// Creates an [EmotionLog] from a SQLite row map.
  factory EmotionLog.fromDbMap(Map<String, dynamic> map) {
    return EmotionLog(
      id: map['id'] as int?,
      childId: (map['child_id'] ?? 0) as int,
      childName: (map['child_name'] ?? 'Unknown') as String,
      emotion: (map['emotion'] ?? '') as String,
      confidence: _parseDouble(map['confidence']),
      timestamp: _parseDate(map['timestamp']),
    );
  }

  /// Converts to a map for SQLite insertion.
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'child_id': childId,
      'child_name': childName,
      'emotion': emotion,
      'confidence': confidence,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  // ── Helpers ────────────────────────────────────────────────────────────────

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

  /// Returns confidence as a percentage string (e.g. "87.3%").
  String get confidencePercent =>
      '${(confidence * 100).toStringAsFixed(1)}%';

  @override
  String toString() =>
      'EmotionLog(id=$id, child=$childName, emotion=$emotion, conf=$confidence)';
}
