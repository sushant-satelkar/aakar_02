import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'basic_game_shell.dart';

/// 🔷 Patterns Game — complete the repeating pattern, 15 pts per correct answer
class PatternsGame extends StatefulWidget {
  const PatternsGame({super.key});
  @override
  State<PatternsGame> createState() => _PatternsGameState();
}

class _PatternsGameState extends State<PatternsGame> {
  static const _patterns = [
    {'sequence': ['🔴','🔵','🔴','🔵','🔴','?'], 'answer': '🔵', 'options': ['🔵','🟢','🟡']},
    {'sequence': ['⭐','⭐','🌙','⭐','⭐','?'], 'answer': '🌙', 'options': ['🌙','☀️','⭐']},
    {'sequence': ['🐱','🐶','🐱','🐶','🐱','?'], 'answer': '🐶', 'options': ['🐱','🐶','🐰']},
    {'sequence': ['🟩','🟩','🟥','🟩','🟩','?'], 'answer': '🟥', 'options': ['🟩','🟥','🟦']},
    {'sequence': ['🎈','🎀','🎈','🎀','🎈','?'], 'answer': '🎀', 'options': ['🎈','🎀','🎁']},
    {'sequence': ['1️⃣','2️⃣','1️⃣','2️⃣','1️⃣','?'], 'answer': '2️⃣', 'options': ['1️⃣','2️⃣','3️⃣']},
  ];

  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return BasicGameShell(
      gameTitle: 'Patterns',
      gameEmoji: '🔷',
      pointsPerCorrect: 15,
      accentColor: const Color(0xFF14B8A6),
      gameContent: (ctx, onCorrect, onGameOver) {
        final p = _patterns[_index];
        final seq = p['sequence'] as List<String>;
        final answer = p['answer'] as String;
        final options = p['options'] as List<String>;
        return Column(children: [
          const SizedBox(height: 24),
          Text('What comes next?',
              style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.w800, color: const Color(0xFF374151))),
          Text('Pattern ${_index + 1} / ${_patterns.length}',
              style: GoogleFonts.inter(fontSize: 13, color: const Color(0xFF9CA3AF))),
          const SizedBox(height: 48),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: seq.map((s) => Container(
                width: 48, height: 56,
                decoration: BoxDecoration(
                  color: s == '?' ? const Color(0xFF14B8A6).withValues(alpha: 0.1) : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: s == '?' ? const Color(0xFF14B8A6) : const Color(0xFFE5E7EB),
                    width: s == '?' ? 2 : 1,
                  ),
                ),
                child: Center(child: Text(s, style: const TextStyle(fontSize: 26))),
              )).toList(),
            ),
          ),
          const SizedBox(height: 56),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: options.map((opt) => GestureDetector(
              onTap: () {
                final isCorrect = opt == answer;
                onCorrect(isCorrect ? 15 : 0, accuracy: isCorrect ? 100 : 0);
                _showFeedback(ctx, isCorrect);
                if (isCorrect) {
                  Future.delayed(const Duration(milliseconds: 900), () {
                    if (!mounted) return;
                    setState(() {
                      if (_index < _patterns.length - 1) { _index++; } else { onGameOver(); }
                    });
                  });
                }
              },
              child: Container(
                width: 80, height: 90,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFF14B8A6).withValues(alpha: 0.3)),
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 8)],
                ),
                child: Center(child: Text(opt, style: const TextStyle(fontSize: 40))),
              ),
            )).toList(),
          ),
        ]);
      },
    );
  }

  void _showFeedback(BuildContext ctx, bool isCorrect) {
    ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(
      content: Text(isCorrect ? '✅ Correct! +15 pts' : '❌ Try again!',
          style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.w700)),
      backgroundColor: isCorrect ? const Color(0xFF10B981) : const Color(0xFFEF4444),
      duration: const Duration(milliseconds: 700),
      behavior: SnackBarBehavior.floating,
      margin: const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ));
  }
}
