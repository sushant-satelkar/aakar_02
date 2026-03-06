import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:animate_do/animate_do.dart';
import 'package:provider/provider.dart';
import '../../localization/app_localizations.dart';
import '../../providers/language_provider.dart';
import '../../database/database_helper.dart';

/// 💡 AI Exercise Recommendations — suggests exercises based on emotion data
class AiRecommendationsPage extends StatefulWidget {
  final int teacherId;
  const AiRecommendationsPage({super.key, required this.teacherId});

  @override
  State<AiRecommendationsPage> createState() => _AiRecommendationsPageState();
}

class _AiRecommendationsPageState extends State<AiRecommendationsPage> {
  final _db = DatabaseHelper.instance;
  List<Map<String, dynamic>> _students = [];
  Map<String, dynamic>? _weakestStudent;
  String? _weakestEmotion;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final students = await _db.getStudentsByTeacher(widget.teacherId);
    // Find student with lowest average confidence
    double lowestConf = double.infinity;
    Map<String, dynamic>? weak;
    String? weakEmotion;
    for (final s in students) {
      final logs = await _db.getEmotionLogsByUser(s['id'] as int);
      if (logs.isNotEmpty) {
        final avg = logs.fold<double>(0, (acc, l) => acc + ((l['confidence'] as double?) ?? 0.0)) / logs.length;
        if (avg < lowestConf) {
          lowestConf = avg;
          weak = s;
          // Most confusing emotion
          final Map<String, int> counts = {};
          for (final l in logs) {
            final e = l['emotion'] as String? ?? 'unknown';
            counts[e] = (counts[e] ?? 0) + 1;
          }
          weakEmotion = counts.entries.fold(counts.entries.first, (a, b) => a.value < b.value ? a : b).key;
        }
      }
    }
    if (mounted) setState(() { _students = students; _weakestStudent = weak; _weakestEmotion = weakEmotion; _loading = false; });
  }

  List<_Exercise> _exercises(BuildContext ctx) => [
    _Exercise(
      emoji: '🤝',
      title: translate('face_expression_match'),
      subtitle: 'Match printed face cards with emotion words.',
      target: 'anger, disgust',
      color: Colors.red,
    ),
    _Exercise(
      emoji: '📖',
      title: translate('emotion_storytelling'),
      subtitle: 'Identify emotions of story characters.',
      target: 'fear, surprise',
      color: Colors.orange,
    ),
    _Exercise(
      emoji: '🎤',
      title: translate('voice_tone_recognition'),
      subtitle: 'Listen to audio clips in different emotional tones.',
      target: 'sad, neutral',
      color: Colors.blue,
    ),
    _Exercise(
      emoji: '👐',
      title: translate('gesture_imitation'),
      subtitle: 'Imitate teacher gestures expressing emotions.',
      target: 'all emotions',
      color: Colors.green,
    ),
    _Exercise(
      emoji: '🃏',
      title: translate('emotion_flashcards'),
      subtitle: 'Daily flashcard drill to reinforce emotion names.',
      target: 'all emotions',
      color: Colors.purple,
    ),
    _Exercise(
      emoji: '🎭',
      title: translate('expression_mimic'),
      subtitle: 'Mirror teacher expressions in pairs.',
      target: 'happy, sad',
      color: Colors.teal,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    context.watch<LanguageProvider>();
    final exercises = _exercises(context);
    return Scaffold(
      backgroundColor: const Color(0xFFF1F8F5),
      appBar: AppBar(
        title: Text(translate('ai_exercise_recommendations'),
            style: GoogleFonts.outfit(fontWeight: FontWeight.w700)),
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (_weakestStudent != null) ...[
                    FadeInDown(
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                              colors: [Color(0xFF2E7D32), Color(0xFF00897B)]),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          const Text('🤖 AI Insight', style: TextStyle(color: Colors.white70, fontSize: 12)),
                          const SizedBox(height: 4),
                          Text(
                            '${_weakestStudent!['name']} needs focus on "${_weakestEmotion ?? '-'}" emotion recognition.',
                            style: GoogleFonts.outfit(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 6),
                          Text('Try the exercises below for best results.',
                              style: GoogleFonts.inter(color: Colors.white70, fontSize: 13)),
                        ]),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  Text(translate('ai_exercise_recommendations'),
                      style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 12),
                  ...exercises.asMap().entries.map((e) {
                    final ex = e.value;
                    return FadeInLeft(
                      delay: Duration(milliseconds: e.key * 70),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [BoxShadow(color: ex.color.withValues(alpha: 0.12), blurRadius: 10, offset: const Offset(0, 4))],
                        ),
                        child: Row(children: [
                          Container(
                            width: 48, height: 48,
                            decoration: BoxDecoration(
                                color: ex.color.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(14)),
                            child: Center(child: Text(ex.emoji, style: const TextStyle(fontSize: 24))),
                          ),
                          const SizedBox(width: 14),
                          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(ex.title, style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.w700)),
                            Text(ex.subtitle, style: GoogleFonts.inter(fontSize: 12, color: Colors.grey.shade600)),
                            Text('Best for: ${ex.target}', style: TextStyle(fontSize: 11, color: ex.color, fontWeight: FontWeight.w600)),
                          ])),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: ex.color,
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('${translate('launch_activity')}: ${ex.title}'),
                                    backgroundColor: ex.color),
                              );
                            },
                            child: Text(translate('launch_activity'),
                                style: const TextStyle(color: Colors.white, fontSize: 11)),
                          ),
                        ]),
                      ),
                    );
                  }),
                ],
              ),
            ),
    );
  }
}

class _Exercise {
  final String emoji, title, subtitle, target;
  final Color color;
  const _Exercise({required this.emoji, required this.title, required this.subtitle, required this.target, required this.color});
}
