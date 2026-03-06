import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../database/database_helper.dart';

/// 💡 AI Recommendations Page — rule-based exercise suggestions from session data
class AiRecommendationsPage extends StatefulWidget {
  const AiRecommendationsPage({super.key});
  @override
  State<AiRecommendationsPage> createState() => _AiRecommendationsPageState();
}

class _AiRecommendationsPageState extends State<AiRecommendationsPage> {
  final _db = DatabaseHelper.instance;
  List<Map<String, dynamic>> _children = [];
  bool _loading = true;

  static const _green = Color(0xFF43A047);

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() => _loading = true);
    final kids = await _db.getAllTherapyChildren();
    if (mounted) setState(() { _children = kids; _loading = false; });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFFF0F4FF),
    appBar: AppBar(
      flexibleSpace: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [_green, Color(0xFF191654)],
            begin: Alignment.topLeft, end: Alignment.bottomRight,
          ),
        ),
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.white),
        onPressed: () => Navigator.pop(context),
      ),
      title: Text('AI Recommendations', style: GoogleFonts.outfit(
          fontSize: 17, fontWeight: FontWeight.w700, color: Colors.white)),
      backgroundColor: Colors.transparent,
      elevation: 0,
    ),
    body: _loading
        ? const Center(child: CircularProgressIndicator(color: _green))
        : SingleChildScrollView(
            padding: const EdgeInsets.all(18),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _infoCard(),
              const SizedBox(height: 20),
              Text('Child-Level Recommendations', style: GoogleFonts.outfit(
                  fontSize: 16, fontWeight: FontWeight.w800, color: const Color(0xFF1A1A2E))),
              const SizedBox(height: 12),
              ..._children.map(_childRecommendationCard),
              const SizedBox(height: 20),
              Text('General Exercise Library', style: GoogleFonts.outfit(
                  fontSize: 16, fontWeight: FontWeight.w800, color: const Color(0xFF1A1A2E))),
              const SizedBox(height: 12),
              ..._generalExercises().map(_exerciseCard),
            ]),
          ),
  );

  Widget _infoCard() => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        colors: [_green, Color(0xFF00BCD4)],
        begin: Alignment.topLeft, end: Alignment.bottomRight,
      ),
      borderRadius: BorderRadius.circular(18),
    ),
    child: Row(children: [
      const Text('💡', style: TextStyle(fontSize: 36)),
      const SizedBox(width: 14),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Rule-Based Engine', style: GoogleFonts.outfit(
            fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white)),
        Text('Exercises are suggested based on each child\'s accuracy score and session history.',
            style: const TextStyle(fontSize: 12, color: Color(0xCCFFFFFF), height: 1.4)),
      ])),
    ]),
  );

  Widget _childRecommendationCard(Map<String, dynamic> child) {
    final acc = (child['accuracy'] as double?) ?? 0.0;
    final recs = _getRecs(acc);
    final color = acc >= 70
        ? _green
        : acc >= 50 ? const Color(0xFFFF9800) : const Color(0xFFE53935);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [BoxShadow(
          color: color.withValues(alpha: 0.12),
          blurRadius: 10, offset: const Offset(0, 4),
        )],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Text(child['name'] as String, style: GoogleFonts.outfit(
              fontSize: 15, fontWeight: FontWeight.w800)),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text('${acc.toStringAsFixed(0)}%',
                style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.w700)),
          ),
        ]),
        const SizedBox(height: 10),
        ...recs.map((r) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              margin: const EdgeInsets.only(top: 4),
              width: 7, height: 7,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 10),
            Expanded(child: Text(r, style: const TextStyle(fontSize: 13, height: 1.4))),
          ]),
        )),
      ]),
    );
  }

  List<String> _getRecs(double acc) {
    if (acc < 50) {
      return [
        'Start with basic emotion flashcards (Happy, Sad, Angry)',
        'Use large clear emoji images for recognition practice',
        'Practice 1 emotion per session only — avoid overwhelm',
        'Introduce mirror exercises to replicate expressions',
      ];
    } else if (acc < 70) {
      return [
        'Introduce facial expression comparison exercises',
        'Practice Sad vs Angry differentiation with side-by-side images',
        'Add voice tone differentiation exercises',
        'Use social stories to explain emotional context',
      ];
    } else {
      return [
        'Progress to complex emotion scenarios (mixed feelings)',
        'Introduce cartoon emotion identification tasks',
        'Try emotion charades activity for generalization',
        'Focus on subtle expressions: Surprise vs. Fear',
      ];
    }
  }

  List<Map<String, String>> _generalExercises() => [
    {'emoji': '🃏', 'title': 'Emotion Flashcard Practice', 'desc': 'Show emotion cards and ask child to name the feeling. 10 minutes daily.'},
    {'emoji': '🪞', 'title': 'Mirror Expression Exercise', 'desc': 'Child replicates expressions in mirror. Builds self-awareness of facial cues.'},
    {'emoji': '🎭', 'title': 'Emotion Role Play', 'desc': 'Therapist acts out a scenario, child identifies the emotion shown.'},
    {'emoji': '📺', 'title': 'Cartoon Emotion Hunt', 'desc': 'Pause a cartoon and ask child to identify what the character is feeling.'},
    {'emoji': '🎤', 'title': 'Voice Tone Differentiation', 'desc': 'Play voice clips at different tones — child identifies happy, sad, or angry voice.'},
    {'emoji': '📖', 'title': 'Social Stories', 'desc': 'Read short stories describing emotions in context. Discuss afterwards.'},
  ];

  Widget _exerciseCard(Map<String, String> ex) => Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [BoxShadow(
        color: Colors.black.withValues(alpha: 0.04),
        blurRadius: 8, offset: const Offset(0, 3),
      )],
    ),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(
        width: 44, height: 44,
        decoration: BoxDecoration(
          color: _green.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(child: Text(ex['emoji']!, style: const TextStyle(fontSize: 22))),
      ),
      const SizedBox(width: 14),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(ex['title']!, style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.w700)),
        const SizedBox(height: 4),
        Text(ex['desc']!, style: const TextStyle(fontSize: 12, color: Colors.grey, height: 1.4)),
      ])),
    ]),
  );
}
