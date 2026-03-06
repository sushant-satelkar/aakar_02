import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'basic_game_shell.dart';

/// 🔡 Match Uppercase with Lowercase — 10 pts per correct match
class UppercaseLowercaseGame extends StatefulWidget {
  const UppercaseLowercaseGame({super.key});
  @override
  State<UppercaseLowercaseGame> createState() => _UppercaseLowercaseGameState();
}

class _UppercaseLowercaseGameState extends State<UppercaseLowercaseGame> {
  static const _pairs = ['A-a','B-b','C-c','D-d','E-e','F-f','G-g','H-h','I-i','J-j'];
  final _rng = Random();
  int _round = 0;
  String? _selectedUpper;
  int _score = 0;

  List<String> _currentOptions = [];

  @override
  void initState() {
    super.initState();
    _generateRound();
  }

  void _generateRound() {
    final pair = _pairs[_round];
    final correct = pair.split('-')[1];
    final wrongs = _pairs
        .where((p) => p != pair)
        .map((p) => p.split('-')[1])
        .toList()..shuffle(_rng);
    _currentOptions = ([correct, wrongs[0], wrongs[1]])..shuffle(_rng);
  }

  @override
  Widget build(BuildContext context) {
    return BasicGameShell(
      gameTitle: 'Upper & Lowercase',
      gameEmoji: '🔡',
      pointsPerCorrect: 10,
      accentColor: const Color(0xFF10B981),
      gameContent: (ctx, onCorrect, onGameOver) {
        final pair = _pairs[_round];
        final upper = pair.split('-')[0];
        final correct = pair.split('-')[1];

        return Column(children: [
          const SizedBox(height: 24),
          Text('Match the lowercase letter!',
              style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.w700, color: const Color(0xFF374151))),
          const SizedBox(height: 6),
          Text('Round ${_round + 1} / ${_pairs.length}',
              style: GoogleFonts.inter(fontSize: 13, color: const Color(0xFF9CA3AF))),
          const SizedBox(height: 40),
          Container(
            width: 120, height: 120,
            decoration: BoxDecoration(
              color: const Color(0xFF10B981).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFF10B981), width: 2),
            ),
            child: Center(child: Text(upper,
                style: const TextStyle(fontSize: 72, fontWeight: FontWeight.w900, color: Color(0xFF10B981)))),
          ),
          const SizedBox(height: 48),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: _currentOptions.map((opt) {
                return GestureDetector(
                  onTap: () {
                    final isCorrect = opt == correct;
                    onCorrect(isCorrect ? 10 : 0, accuracy: isCorrect ? 100 : 0);
                    ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(
                      content: Text(isCorrect ? '✅ Correct! +10 pts' : '❌ Try again!',
                          style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.w700)),
                      backgroundColor: isCorrect ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                      duration: const Duration(milliseconds: 800),
                      behavior: SnackBarBehavior.floating,
                      margin: const EdgeInsets.all(16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ));
                    if (isCorrect) {
                      Future.delayed(const Duration(milliseconds: 900), () {
                        if (!mounted) return;
                        setState(() {
                          if (_round < _pairs.length - 1) {
                            _round++;
                            _generateRound();
                          } else {
                            onGameOver();
                          }
                        });
                      });
                    }
                  },
                  child: Container(
                    width: 90, height: 90,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.3), width: 1.5),
                      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 8)],
                    ),
                    child: Center(child: Text(opt,
                        style: const TextStyle(fontSize: 48, fontWeight: FontWeight.w900, color: Color(0xFF374151)))),
                  ),
                );
              }).toList(),
            ),
          ),
        ]);
      },
    );
  }
}
