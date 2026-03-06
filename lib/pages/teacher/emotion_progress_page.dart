import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:animate_do/animate_do.dart';
import 'package:provider/provider.dart';
import '../../localization/app_localizations.dart';
import '../../providers/language_provider.dart';
import '../../database/database_helper.dart';

/// 📊 Emotion Progress Page — shows emotion detection accuracy per student
class EmotionProgressPage extends StatefulWidget {
  final int teacherId;
  const EmotionProgressPage({super.key, required this.teacherId});

  @override
  State<EmotionProgressPage> createState() => _EmotionProgressPageState();
}

class _EmotionProgressPageState extends State<EmotionProgressPage> {
  final _db = DatabaseHelper.instance;
  List<Map<String, dynamic>> _students = [];
  Map<int, List<Map<String, dynamic>>> _emotionData = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final students = await _db.getStudentsByTeacher(widget.teacherId);
    final Map<int, List<Map<String, dynamic>>> data = {};
    for (final s in students) {
      final logs = await _db.getEmotionLogsByUser(s['id'] as int);
      data[s['id'] as int] = logs;
    }
    if (mounted) setState(() { _students = students; _emotionData = data; _loading = false; });
  }

  @override
  Widget build(BuildContext context) {
    context.watch<LanguageProvider>();
    return Scaffold(
      backgroundColor: const Color(0xFFF1F8F5),
      appBar: AppBar(
        title: Text(translate('emotion_learning_progress'),
            style: GoogleFonts.outfit(fontWeight: FontWeight.w700)),
        backgroundColor: const Color(0xFF1565C0),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _students.isEmpty
              ? _emptyState()
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _students.length,
                    itemBuilder: (_, i) => FadeInLeft(
                      delay: Duration(milliseconds: i * 70),
                      child: _buildStudentAnalytics(_students[i]),
                    ),
                  ),
                ),
    );
  }

  Widget _buildStudentAnalytics(Map<String, dynamic> student) {
    final id = student['id'] as int;
    final name = student['name'] as String? ?? '—';
    final logs = _emotionData[id] ?? [];

    if (logs.isEmpty) {
      return _infoCard(name, null);
    }

    // Compute emotion counts
    final Map<String, int> counts = {};
    for (final log in logs) {
      final e = log['emotion'] as String? ?? 'unknown';
      counts[e] = (counts[e] ?? 0) + 1;
    }
    final total = logs.length;
    final avgConf = logs.fold<double>(0, (s, l) => s + ((l['confidence'] as double?) ?? 0.0)) / total;

    return _infoCard(name, _buildChartSection(counts, total, avgConf));
  }

  Widget _infoCard(String name, Widget? content) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [BoxShadow(color: Colors.blue.withValues(alpha: 0.08), blurRadius: 12)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const CircleAvatar(radius: 18, backgroundColor: Color(0xFFE3F2FD),
                child: Text('📊', style: TextStyle(fontSize: 16))),
            const SizedBox(width: 10),
            Text(name, style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w700)),
          ]),
          const SizedBox(height: 12),
          content ?? Center(
            child: Text(translate('no_activity_recorded'),
                style: GoogleFonts.inter(color: Colors.grey, fontSize: 13)),
          ),
        ],
      ),
    );
  }

  Widget _buildChartSection(Map<String, int> counts, int total, double avgConf) {
    const colors = [Colors.blue, Colors.green, Colors.orange, Colors.red, Colors.purple, Colors.teal];
    final entries = counts.entries.toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('${translate('accuracy_percent')}: ${(avgConf * 100).toStringAsFixed(1)}%',
            style: GoogleFonts.inter(fontSize: 13, color: Colors.blue.shade700, fontWeight: FontWeight.w600)),
        const SizedBox(height: 10),
        Text('Total sessions: $total',
            style: GoogleFonts.inter(fontSize: 12, color: Colors.grey)),
        const SizedBox(height: 12),
        ...entries.asMap().entries.map((e) {
          final pct = e.value.value / total;
          final color = colors[e.key % colors.length];
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Text(e.value.key, style: const TextStyle(fontSize: 12)),
                const Spacer(),
                Text('${e.value.value} (${(pct * 100).toStringAsFixed(0)}%)',
                    style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.w600)),
              ]),
              const SizedBox(height: 4),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: pct,
                  minHeight: 8,
                  backgroundColor: color.withValues(alpha: 0.15),
                  valueColor: AlwaysStoppedAnimation(color),
                ),
              ),
            ]),
          );
        }),
      ],
    );
  }

  Widget _emptyState() => Center(
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      const Text('📊', style: TextStyle(fontSize: 56)),
      const SizedBox(height: 12),
      Text(translate('no_students_assigned'),
          style: GoogleFonts.outfit(fontSize: 16, color: Colors.grey)),
    ]),
  );
}
