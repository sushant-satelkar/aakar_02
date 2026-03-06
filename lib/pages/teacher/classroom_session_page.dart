import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:animate_do/animate_do.dart';
import 'package:provider/provider.dart';
import '../../localization/app_localizations.dart';
import '../../providers/language_provider.dart';
import '../../database/database_helper.dart';

/// 🖥️ Classroom Session Monitor — shows recent emotion activity and game progress
class ClassroomSessionPage extends StatefulWidget {
  final int teacherId;
  const ClassroomSessionPage({super.key, required this.teacherId});

  @override
  State<ClassroomSessionPage> createState() => _ClassroomSessionPageState();
}

class _ClassroomSessionPageState extends State<ClassroomSessionPage> {
  final _db = DatabaseHelper.instance;
  List<Map<String, dynamic>> _students = [];
  List<Map<String, dynamic>> _allLogs = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final students = await _db.getStudentsByTeacher(widget.teacherId);
    final List<Map<String, dynamic>> logs = [];
    for (final s in students) {
      final studentLogs = await _db.getEmotionLogsByUser(s['id'] as int);
      for (final l in studentLogs.take(5)) {
        logs.add({...l, 'student_name': s['name']});
      }
    }
    logs.sort((a, b) => (b['timestamp'] as String).compareTo(a['timestamp'] as String));
    if (mounted) setState(() { _students = students; _allLogs = logs; _loading = false; });
  }

  @override
  Widget build(BuildContext context) {
    context.watch<LanguageProvider>();
    return Scaffold(
      backgroundColor: const Color(0xFFF1F8F5),
      appBar: AppBar(
        title: Text(translate('classroom_session_monitor'),
            style: GoogleFonts.outfit(fontWeight: FontWeight.w700)),
        backgroundColor: const Color(0xFF6A1B9A),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: _students.isEmpty
                  ? _emptyState()
                  : ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        _summaryRow(),
                        const SizedBox(height: 16),
                        Text(translate('recent_sessions'),
                            style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 10),
                        if (_allLogs.isEmpty)
                          Padding(
                            padding: const EdgeInsets.all(24),
                            child: Center(
                              child: Text(translate('no_activity_recorded'),
                                  style: GoogleFonts.inter(color: Colors.grey)),
                            ),
                          )
                        else
                          ..._allLogs.take(20).toList().asMap().entries.map(
                            (e) => FadeInLeft(
                              delay: Duration(milliseconds: e.key * 50),
                              child: _buildLogCard(e.value),
                            ),
                          ),
                      ],
                    ),
            ),
    );
  }

  Widget _summaryRow() {
    return Row(children: [
      _statBox('${_students.length}', translate('assigned_students'), const Color(0xFF6A1B9A)),
      const SizedBox(width: 10),
      _statBox('${_allLogs.length}', 'Detected Emotions', Colors.blue),
    ]);
  }

  Widget _statBox(String val, String label, Color color) => Expanded(
    child: Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: color.withValues(alpha: 0.15), blurRadius: 10)],
      ),
      child: Column(children: [
        Text(val, style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.w800, color: color)),
        Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, color: Colors.grey)),
      ]),
    ),
  );

  Widget _buildLogCard(Map<String, dynamic> log) {
    final emotion = log['emotion'] as String? ?? '—';
    final confidence = ((log['confidence'] as double?) ?? 0.0) * 100;
    final timestamp = log['timestamp'] as String? ?? '—';
    final studentName = log['student_name'] as String? ?? '—';
    final emotionEmoji = {
      'happy': '😊', 'sad': '😢', 'angry': '😠',
      'fear': '😨', 'surprise': '😮', 'neutral': '😐', 'disgust': '🤢'
    }[emotion.toLowerCase()] ?? '🎭';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8)],
      ),
      child: Row(children: [
        Text(emotionEmoji, style: const TextStyle(fontSize: 28)),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(studentName, style: GoogleFonts.outfit(fontWeight: FontWeight.w700, fontSize: 14)),
          Text('Emotion: $emotion • ${confidence.toStringAsFixed(0)}% conf.',
              style: GoogleFonts.inter(fontSize: 12, color: Colors.grey.shade600)),
          Text(timestamp.length > 16 ? timestamp.substring(0, 16) : timestamp,
              style: const TextStyle(fontSize: 11, color: Colors.grey)),
        ])),
      ]),
    );
  }

  Widget _emptyState() => Center(
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      const Text('🖥️', style: TextStyle(fontSize: 56)),
      const SizedBox(height: 12),
      Text(translate('no_students_assigned'),
          style: GoogleFonts.outfit(fontSize: 16, color: Colors.grey)),
    ]),
  );
}
