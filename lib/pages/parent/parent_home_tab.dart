import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:animate_do/animate_do.dart';
import '../../providers/emotion_history_provider.dart';
import '../../providers/language_provider.dart';
import '../../localization/app_localizations.dart';

/// 🏠 Parent Home Tab — child progress + shortcuts (localized)
class ParentHomeTab extends StatelessWidget {
  final String userName;
  const ParentHomeTab({super.key, required this.userName});

  static const _purple = Color(0xFF7C4DFF);
  static const _navy   = Color(0xFF1A1A2E);

  @override
  Widget build(BuildContext context) {
    context.watch<LanguageProvider>(); // rebuild on language change
    final history      = context.watch<EmotionHistoryProvider>();
    final distribution = history.getEmotionDistribution();
    final total        = history.history.length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FadeInDown(child: _welcomeBanner(userName, total)),
          const SizedBox(height: 24),
          FadeInDown(
            delay: const Duration(milliseconds: 100),
            child: Text(translate('child_emotion_progress'),
                style: GoogleFonts.outfit(
                    fontSize: 16, fontWeight: FontWeight.w800, color: _navy)),
          ),
          const SizedBox(height: 12),
          FadeInDown(
            delay: const Duration(milliseconds: 150),
            child: _buildProgressSection(distribution),
          ),
          const SizedBox(height: 24),
          FadeInUp(
            delay: const Duration(milliseconds: 200),
            child: _findHelpCard(context),
          ),
          const SizedBox(height: 24),
          FadeInUp(
            delay: const Duration(milliseconds: 250),
            child: Text(translate('quick_calming_tips'),
                style: GoogleFonts.outfit(
                    fontSize: 16, fontWeight: FontWeight.w800, color: _navy)),
          ),
          const SizedBox(height: 12),
          FadeInUp(
            delay: const Duration(milliseconds: 300),
            child: _calmingCard(context),
          ),
          const SizedBox(height: 24),
          FadeInUp(
            delay: const Duration(milliseconds: 350),
            child: Text(translate('autism_signs_watch'),
                style: GoogleFonts.outfit(
                    fontSize: 16, fontWeight: FontWeight.w800, color: _navy)),
          ),
          const SizedBox(height: 12),
          FadeInUp(
            delay: const Duration(milliseconds: 400),
            child: _autismSignsCard(),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _welcomeBanner(String name, int total) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
          colors: [_purple, _navy],
          begin: Alignment.topLeft, end: Alignment.bottomRight),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(children: [
      const Text('👋', style: TextStyle(fontSize: 36)),
      const SizedBox(width: 14),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('${name.split(' ').first}!',
            style: GoogleFonts.outfit(
                fontSize: 20, fontWeight: FontWeight.w800, color: Colors.white)),
        Text('$total ${translate('total_scans_label')}',
            style: const TextStyle(fontSize: 13, color: Colors.white70, height: 1.3)),
      ])),
    ]),
  );

  Widget _buildProgressSection(Map<String, int> distribution) {
    const emotions = [
      ('😊', 'Happy',    Color(0xFFFFB300)),
      ('😢', 'Sad',      Color(0xFF42A5F5)),
      ('😡', 'Angry',    Color(0xFFEF5350)),
      ('😐', 'Neutral',  Color(0xFF66BB6A)),
      ('😲', 'Surprise', Color(0xFFAB47BC)),
      ('😨', 'Fear',     Color(0xFF78909C)),
    ];
    final total = distribution.values.fold(0, (a, b) => a + b);

    if (total == 0) {
      return _card(child: Center(child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Text(translate('no_scans_yet'),
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.grey, fontSize: 13, height: 1.5)),
      )));
    }

    return Column(children: emotions.map((e) {
      final count = distribution[e.$2] ?? 0;
      final pct   = count / total;
      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: _card(child: Row(children: [
          Text(e.$1, style: const TextStyle(fontSize: 26)),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Text(e.$2, style: GoogleFonts.outfit(
                  fontSize: 14, fontWeight: FontWeight.w700)),
              const Spacer(),
              Text('${(pct * 100).toStringAsFixed(0)}%',
                  style: TextStyle(fontSize: 13, color: e.$3, fontWeight: FontWeight.w700)),
            ]),
            const SizedBox(height: 6),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: pct),
              duration: const Duration(milliseconds: 800),
              builder: (_, v, __) => ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: v, minHeight: 8,
                  backgroundColor: e.$3.withValues(alpha: 0.15),
                  valueColor: AlwaysStoppedAnimation(e.$3),
                ),
              ),
            ),
          ])),
        ])),
      );
    }).toList());
  }

  Widget _findHelpCard(BuildContext context) => GestureDetector(
    onTap: () => Navigator.pushNamed(context, '/parent/therapy-centers'),
    child: Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
            colors: [Color(0xFF43C6AC), Color(0xFF191654)],
            begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(14)),
          child: const Text('🏥', style: TextStyle(fontSize: 28)),
        ),
        const SizedBox(width: 16),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(translate('find_professional_help'),
              style: GoogleFonts.outfit(
                  fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white)),
          Text(translate('find_help_subtitle'),
              style: const TextStyle(fontSize: 12, color: Colors.white70)),
        ])),
        const Icon(Icons.arrow_forward_ios, color: Colors.white70, size: 18),
      ]),
    ),
  );

  Widget _calmingCard(BuildContext context) => _card(
    borderColor: const Color(0xFFEF5350),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      ...[
        translate('tip_quiet_space'),
        translate('tip_reduce_lights'),
        translate('tip_comfort_items'),
        translate('tip_calm_words'),
        translate('tip_give_time'),
      ].map((t) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            margin: const EdgeInsets.only(top: 5), width: 6, height: 6,
            decoration: const BoxDecoration(
                color: Color(0xFFEF5350), shape: BoxShape.circle),
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(t, style: const TextStyle(fontSize: 13, height: 1.4))),
        ]),
      )),
      const SizedBox(height: 10),
      Row(children: [
        Expanded(child: _btn(context, translate('breathing'), '/breathing-exercise',
            const Color(0xFF00BCD4))),
        const SizedBox(width: 10),
        Expanded(child: _btn(context, translate('calm_mode'), '/calm-mode', _purple)),
      ]),
    ]),
  );

  Widget _autismSignsCard() => _card(
    borderColor: _purple,
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _signGroup(translate('early_signs'), [
        'Limited or no eye contact',
        'Delayed speech or language',
        'Repetitive movements',
        'Loss of previously learned skills',
      ]),
      const SizedBox(height: 12),
      _signGroup(translate('communication_signs'), [
        "Difficulty understanding others' emotions",
        'Prefers playing alone',
        'Unusual speech patterns',
      ]),
      const SizedBox(height: 12),
      _signGroup(translate('behavior_signs'), [
        'Strong need for routine',
        'Intense focus on specific interests',
        'Meltdowns when overwhelmed',
      ]),
    ]),
  );

  Widget _signGroup(String title, List<String> items) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(title, style: GoogleFonts.outfit(
          fontSize: 13, fontWeight: FontWeight.w700, color: _purple)),
      const SizedBox(height: 6),
      ...items.map((s) => Padding(
        padding: const EdgeInsets.only(bottom: 5),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            margin: const EdgeInsets.only(top: 5), width: 5, height: 5,
            decoration: const BoxDecoration(color: _purple, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(s, style: const TextStyle(fontSize: 13, height: 1.4))),
        ]),
      )),
    ],
  );

  Widget _btn(BuildContext context, String label, String route, Color color) =>
      ElevatedButton(
        onPressed: () => Navigator.pushNamed(context, route),
        style: ElevatedButton.styleFrom(
          backgroundColor: color, foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 0,
        ),
        child: Text(label, style: GoogleFonts.outfit(
            fontSize: 13, fontWeight: FontWeight.w700)),
      );

  Widget _card({required Widget child, Color? borderColor}) => Container(
    width: double.infinity, padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white, borderRadius: BorderRadius.circular(16),
      border: borderColor != null
          ? Border.all(color: borderColor.withValues(alpha: 0.4), width: 1.5) : null,
      boxShadow: [BoxShadow(
          color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 3))],
    ),
    child: child,
  );
}
