import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:animate_do/animate_do.dart';
import '../../database/database_helper.dart';
import 'session_history_page.dart';
import 'therapy_goals_page.dart';
import 'parent_messages_page.dart';
import 'pdf_report_page.dart';
import 'emotion_analytics_page.dart';

/// 👤 Child Profile Page — full overview + navigation to child-specific features
class ChildProfilePage extends StatefulWidget {
  final int childId;
  const ChildProfilePage({super.key, required this.childId});

  @override
  State<ChildProfilePage> createState() => _ChildProfilePageState();
}

class _ChildProfilePageState extends State<ChildProfilePage> {
  final _db = DatabaseHelper.instance;
  Map<String, dynamic>? _child;
  bool _loading = true;

  static const _teal = Color(0xFF43C6AC);
  static const _navy = Color(0xFF191654);

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final c = await _db.getTherapyChildById(widget.childId);
    if (mounted) setState(() { _child = c; _loading = false; });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    if (_child == null) return const Scaffold(body: Center(child: Text('Not found')));
    final c = _child!;
    final acc = (c['accuracy'] as double?) ?? 0.0;
    final progress = (c['progress'] as String?) ?? 'Moderate';
    final progressColor = progress == 'Good'
        ? const Color(0xFF43A047)
        : progress == 'Needs Attention'
            ? const Color(0xFFE53935)
            : const Color(0xFFFF9800);

    return Scaffold(
      backgroundColor: const Color(0xFFF0F4FF),
      body: CustomScrollView(
        slivers: [
          // ── Header ──
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            backgroundColor: _navy,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [_teal, _navy],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 60, 20, 20),
                    child: Row(children: [
                      Container(
                        width: 72, height: 72,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: Center(child: Text(
                          progress == 'Good' ? '👧' : '👦',
                          style: const TextStyle(fontSize: 38),
                        )),
                      ),
                      const SizedBox(width: 16),
                      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(c['name'] as String,
                            style: GoogleFonts.outfit(
                                fontSize: 24, fontWeight: FontWeight.w800, color: Colors.white)),
                        Text('Age ${c['age']}  •  ${c['progress']}',
                            style: const TextStyle(fontSize: 13, color: Colors.white70)),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            color: progressColor.withValues(alpha: 0.25),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text('${acc.toStringAsFixed(0)}% Accuracy',
                              style: TextStyle(
                                  fontSize: 12, color: Colors.white, fontWeight: FontWeight.w700)),
                        ),
                      ]),
                    ]),
                  ),
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                // ── Info Card ──
                FadeInDown(child: _infoCard(c)),
                const SizedBox(height: 18),

                // ── Emotion Summary ──
                FadeInDown(delay: const Duration(milliseconds: 80), child: _emotionSummary(acc)),
                const SizedBox(height: 18),

                // ── Actions ──
                FadeInUp(delay: const Duration(milliseconds: 160),
                    child: Text('Therapy Tools', style: GoogleFonts.outfit(
                        fontSize: 17, fontWeight: FontWeight.w800, color: const Color(0xFF1A1A2E)))),
                const SizedBox(height: 10),
                ..._actions(context, c['id'] as int).asMap().entries.map((e) => FadeInLeft(
                  delay: Duration(milliseconds: 220 + e.key * 60),
                  child: e.value,
                )),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoCard(Map<String, dynamic> c) => _card(
    child: Column(children: [
      _row(Icons.person_outline, 'Name', c['name'] as String),
      _div(),
      _row(Icons.cake_outlined, 'Age', '${c['age']} years'),
      _div(),
      _row(Icons.phone_outlined, 'Parent Contact', c['parent_contact'] as String),
      _div(),
      _row(Icons.calendar_today_outlined, 'Start Date', c['start_date'] as String),
    ]),
  );

  Widget _emotionSummary(double acc) => _card(
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Emotion Recognition Summary', style: GoogleFonts.outfit(
          fontSize: 15, fontWeight: FontWeight.w700, color: const Color(0xFF1A1A2E))),
      const SizedBox(height: 14),
      Row(children: [
        Expanded(child: _emotionGroup('✅ Strengths', ['Happy', 'Surprise', 'Neutral'], const Color(0xFF43A047))),
        const SizedBox(width: 12),
        Expanded(child: _emotionGroup('⚠️ Needs Work', ['Sad', 'Fear', 'Angry'], const Color(0xFFE53935))),
      ]),
      const SizedBox(height: 14),
      Text('Overall Accuracy', style: GoogleFonts.inter(fontSize: 13, color: Colors.grey)),
      const SizedBox(height: 6),
      ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: LinearProgressIndicator(
          value: acc / 100,
          minHeight: 10,
          backgroundColor: _teal.withValues(alpha: 0.15),
          valueColor: const AlwaysStoppedAnimation(_teal),
        ),
      ),
      const SizedBox(height: 4),
      Text('${acc.toStringAsFixed(0)}%', style: GoogleFonts.outfit(
          fontSize: 13, fontWeight: FontWeight.w700, color: _teal)),
    ]),
  );

  Widget _emotionGroup(String title, List<String> emotions, Color color) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(title, style: TextStyle(
          fontSize: 12, fontWeight: FontWeight.w700, color: color)),
      const SizedBox(height: 6),
      ...emotions.map((e) => Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Row(children: [
          Icon(Icons.circle, size: 6, color: color.withValues(alpha: 0.6)),
          const SizedBox(width: 6),
          Text(e, style: const TextStyle(fontSize: 13)),
        ]),
      )),
    ],
  );

  List<Widget> _actions(BuildContext ctx, int childId) => [
    _actionTile(ctx, '📅', 'Session History', 'View & add therapy sessions',
        const Color(0xFF7C4DFF),
        () => Navigator.push(ctx, MaterialPageRoute(builder: (_) => SessionHistoryPage(childId: childId, childName: _child!['name'] as String)))),
    _actionTile(ctx, '📊', 'Emotion Analytics', 'Progress charts & trends',
        const Color(0xFF43C6AC),
        () => Navigator.push(ctx, MaterialPageRoute(builder: (_) => EmotionAnalyticsPage(childId: childId, childName: _child!['name'] as String)))),
    _actionTile(ctx, '🎯', 'Therapy Goals', 'Goal tracking & progress',
        const Color(0xFF00BCD4),
        () => Navigator.push(ctx, MaterialPageRoute(builder: (_) => TherapyGoalsPage(childId: childId, childName: _child!['name'] as String)))),
    _actionTile(ctx, '📩', 'Parent Messages', 'Send feedback to parents',
        const Color(0xFFE91E63),
        () => Navigator.push(ctx, MaterialPageRoute(builder: (_) => ParentMessagesPage(childId: childId, childName: _child!['name'] as String)))),
    _actionTile(ctx, '📄', 'Generate PDF Report', 'Export full therapy report',
        const Color(0xFF5C6BC0),
        () => Navigator.push(ctx, MaterialPageRoute(builder: (_) => PdfReportPage(childId: childId)))),
  ];

  Widget _actionTile(BuildContext ctx, String emoji, String title, String sub,
      Color color, VoidCallback onTap) =>
      GestureDetector(
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [BoxShadow(
              color: color.withValues(alpha: 0.12),
              blurRadius: 10, offset: const Offset(0, 4),
            )],
          ),
          child: Row(children: [
            Container(
              width: 44, height: 44,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(child: Text(emoji, style: const TextStyle(fontSize: 22))),
            ),
            const SizedBox(width: 14),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: GoogleFonts.outfit(
                  fontSize: 14, fontWeight: FontWeight.w700)),
              Text(sub, style: const TextStyle(fontSize: 12, color: Colors.grey)),
            ])),
            const Icon(Icons.chevron_right_rounded, color: Colors.grey),
          ]),
        ),
      );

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

  Widget _row(IconData icon, String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(children: [
      Icon(icon, size: 18, color: _teal),
      const SizedBox(width: 10),
      Text('$label:', style: const TextStyle(fontSize: 13, color: Colors.grey)),
      const SizedBox(width: 6),
      Expanded(child: Text(value, style: GoogleFonts.outfit(
          fontSize: 14, fontWeight: FontWeight.w600))),
    ]),
  );

  Widget _div() => const Divider(height: 1, thickness: 1, color: Color(0xFFF0F0F0));
}
