import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../database/database_helper.dart';

/// 📊 Emotion Analytics Page — weekly trends and accuracy charts
class EmotionAnalyticsPage extends StatefulWidget {
  final int childId;
  final String childName;
  const EmotionAnalyticsPage({super.key, required this.childId, required this.childName});

  @override
  State<EmotionAnalyticsPage> createState() => _EmotionAnalyticsPageState();
}

class _EmotionAnalyticsPageState extends State<EmotionAnalyticsPage> {
  final _db = DatabaseHelper.instance;
  List<Map<String, dynamic>> _sessions = [];
  bool _loading = true;

  static const _teal = Color(0xFF43C6AC);

  // Weekly sample data (emotion counts per week)
  final _weeklyData = [
    {'week': 'W1', 'Happy': 3, 'Sad': 5, 'Angry': 4, 'Neutral': 2},
    {'week': 'W2', 'Happy': 6, 'Sad': 4, 'Angry': 2, 'Neutral': 3},
    {'week': 'W3', 'Happy': 9, 'Sad': 3, 'Angry': 1, 'Neutral': 4},
    {'week': 'W4', 'Happy': 11, 'Sad': 2, 'Angry': 1, 'Neutral': 5},
  ];

  static const _emotionColors = {
    'Happy': Color(0xFFFFC107),
    'Sad': Color(0xFF42A5F5),
    'Angry': Color(0xFFEF5350),
    'Neutral': Color(0xFF78909C),
  };

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() => _loading = true);
    final s = await _db.getSessionsByChild(widget.childId);
    if (mounted) setState(() { _sessions = s; _loading = false; });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFFF0F4FF),
    appBar: AppBar(
      flexibleSpace: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [_teal, Color(0xFF191654)],
            begin: Alignment.topLeft, end: Alignment.bottomRight,
          ),
        ),
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.white),
        onPressed: () => Navigator.pop(context),
      ),
      title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Emotion Analytics', style: GoogleFonts.outfit(
            fontSize: 17, fontWeight: FontWeight.w700, color: Colors.white)),
        Text(widget.childName, style: const TextStyle(fontSize: 12, color: Colors.white70)),
      ]),
      backgroundColor: Colors.transparent,
      elevation: 0,
    ),
    body: _loading
        ? const Center(child: CircularProgressIndicator(color: _teal))
        : SingleChildScrollView(
            padding: const EdgeInsets.all(18),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              // Accuracy trend from real sessions
              if (_sessions.isNotEmpty) ...[
                _sectionTitle('📈 Accuracy Trend (Sessions)'),
                const SizedBox(height: 12),
                _buildAccuracyChart(),
                const SizedBox(height: 24),
              ],

              _sectionTitle('📊 Weekly Emotion Frequency'),
              const SizedBox(height: 12),
              _buildWeeklyChart(),
              const SizedBox(height: 24),

              _sectionTitle('🏆 Emotion Distribution'),
              const SizedBox(height: 12),
              _buildEmotionDistribution(),
              const SizedBox(height: 24),

              _sectionTitle('🔍 Key Insights'),
              const SizedBox(height: 12),
              _buildInsights(),
            ]),
          ),
  );

  Widget _sectionTitle(String t) => Text(t, style: GoogleFonts.outfit(
      fontSize: 16, fontWeight: FontWeight.w800, color: const Color(0xFF1A1A2E)));

  Widget _buildAccuracyChart() {
    return _card(child: Column(children: [
      ..._sessions.asMap().entries.map((e) {
        final acc = (e.value['accuracy'] as double?) ?? 0.0;
        final color = acc >= 70
            ? const Color(0xFF43A047)
            : acc >= 50 ? const Color(0xFFFF9800) : const Color(0xFFEF5350);
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text(
                'Session ${e.key + 1}: ${e.value['activity']}',
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                overflow: TextOverflow.ellipsis,
              )),
              Text('${acc.toStringAsFixed(0)}%',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: color)),
            ]),
            const SizedBox(height: 4),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: acc / 100),
              duration: const Duration(milliseconds: 700),
              builder: (_, v, __) => ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: v, minHeight: 8,
                  backgroundColor: color.withValues(alpha: 0.15),
                  valueColor: AlwaysStoppedAnimation(color),
                ),
              ),
            ),
          ]),
        );
      }),
    ]));
  }

  Widget _buildWeeklyChart() {
    return _card(child: Column(children: [
      // Legend
      Wrap(spacing: 12, runSpacing: 6, children: _emotionColors.entries.map((e) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 10, height: 10,
              decoration: BoxDecoration(color: e.value, shape: BoxShape.circle)),
          const SizedBox(width: 4),
          Text(e.key, style: const TextStyle(fontSize: 11)),
        ],
      )).toList()),
      const SizedBox(height: 16),
      // Bar chart rows
      ..._weeklyData.map((week) {
        final total = ['Happy', 'Sad', 'Angry', 'Neutral']
            .fold(0, (sum, k) => sum + (week[k] as int));
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(children: [
            SizedBox(width: 28,
                child: Text(week['week'] as String,
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600))),
            Expanded(child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: SizedBox(
                height: 18,
                child: Row(children: ['Happy', 'Sad', 'Angry', 'Neutral'].map((e) {
                  final v = (week[e] as int) / total;
                  return Flexible(
                    flex: (week[e] as int),
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: v),
                      duration: const Duration(milliseconds: 700),
                      builder: (_, _, __) => Container(
                        color: _emotionColors[e],
                      ),
                    ),
                  );
                }).toList()),
              ),
            )),
          ]),
        );
      }),
    ]));
  }

  Widget _buildEmotionDistribution() {
    final dist = {'Happy': 42, 'Neutral': 28, 'Sad': 18, 'Angry': 12};
    return _card(child: Column(children: dist.entries.map((e) {
      final color = _emotionColors[e.key] ?? const Color(0xFF78909C);
      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Text(e.key, style: TextStyle(fontWeight: FontWeight.w600, color: color)),
            const Spacer(),
            Text('${e.value}%', style: TextStyle(
                fontSize: 12, color: color, fontWeight: FontWeight.bold)),
          ]),
          const SizedBox(height: 4),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: e.value / 100),
            duration: const Duration(milliseconds: 800),
            builder: (_, v, __) => ClipRRect(
              borderRadius: BorderRadius.circular(5),
              child: LinearProgressIndicator(
                value: v, minHeight: 9,
                backgroundColor: color.withValues(alpha: 0.15),
                valueColor: AlwaysStoppedAnimation(color),
              ),
            ),
          ),
        ]),
      );
    }).toList()));
  }

  Widget _buildInsights() => _card(child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      '😊 Happy emotions are most frequently recognized',
      '📈 Accuracy shows positive upward trend',
      '⚠️ Angry and Sad emotions are often confused — focus area',
      '🎯 Consider introducing emotion flashcard exercises',
      '📅 Week 4 shows strongest improvement overall',
    ].map((t) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(child: Text(t, style: const TextStyle(fontSize: 13, height: 1.4))),
      ]),
    )).toList(),
  ));

  Widget _card({required Widget child}) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      boxShadow: [BoxShadow(
        color: Colors.black.withValues(alpha: 0.05),
        blurRadius: 12, offset: const Offset(0, 4),
      )],
    ),
    child: child,
  );
}
