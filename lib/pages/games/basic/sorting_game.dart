import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'basic_game_shell.dart';

/// 📊 Sorting Game — sort items by category, 15 pts per correct sort
class SortingGame extends StatefulWidget {
  const SortingGame({super.key});
  @override
  State<SortingGame> createState() => _SortingGameState();
}

class _SortingGameState extends State<SortingGame> {
  static const _rounds = [
    {
      'title': 'Sort Animals & Fruits!',
      'categories': ['Animals 🐾', 'Fruits 🍎'],
      'items': ['🐱','🍎','🐶','🍌','🐟','🍇','🐦','🍓'],
      'answers': [0,1,0,1,0,1,0,1], // 0=Animals, 1=Fruits
    },
    {
      'title': 'Sort Big & Small!',
      'categories': ['Big 🐘', 'Small 🐜'],
      'items': ['🐘','🐜','🏠','🐝','🚂','🦋','🌳','🐛'],
      'answers': [0,1,0,1,0,1,0,1],
    },
    {
      'title': 'Sort Day & Night!',
      'categories': ['Day ☀️', 'Night 🌙'],
      'items': ['☀️','🌙','🌻','⭐','🌈','🦉','🐦','🦇'],
      'answers': [0,1,0,1,0,1,0,1],
    },
  ];

  int _round = 0;
  List<int?> _userAnswers = [];
  bool _checked = false;
  bool _correct = false;
  final _rng = Random();
  List<int> _shuffledIdxs = [];

  @override
  void initState() {
    super.initState();
    _setup();
  }

  void _setup() {
    final items = _rounds[_round]['items'] as List;
    _userAnswers = List.filled(items.length, null);
    _shuffledIdxs = List.generate(items.length, (i) => i)..shuffle(_rng);
    _checked = false; _correct = false;
  }

  void _check() {
    final answers = _rounds[_round]['answers'] as List<int>;
    bool allCorrect = true;
    for (int i = 0; i < _userAnswers.length; i++) {
      if (_userAnswers[i] != answers[i]) { allCorrect = false; break; }
    }
    setState(() { _checked = true; _correct = allCorrect; });
  }

  @override
  Widget build(BuildContext context) {
    return BasicGameShell(
      gameTitle: 'Sorting',
      gameEmoji: '📊',
      pointsPerCorrect: 15,
      accentColor: const Color(0xFFD97706),
      gameContent: (ctx, onCorrect, onGameOver) {
        final rd = _rounds[_round];
        final items = rd['items'] as List<String>;
        final categories = rd['categories'] as List<String>;
        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(children: [
            Text(rd['title'] as String,
                style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.w800, color: const Color(0xFF374151))),
            Text('Round ${_round + 1} / ${_rounds.length}',
                style: GoogleFonts.inter(fontSize: 13, color: const Color(0xFF9CA3AF))),
            const SizedBox(height: 20),
            // Category headers
            Row(children: categories.asMap().entries.map((e) => Expanded(child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: e.key == 0 ? const Color(0xFFD97706).withValues(alpha: 0.1) : const Color(0xFF3B82F6).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: e.key == 0 ? const Color(0xFFD97706) : const Color(0xFF3B82F6)),
              ),
              child: Text(e.value, textAlign: TextAlign.center,
                  style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.w700,
                      color: e.key == 0 ? const Color(0xFFD97706) : const Color(0xFF3B82F6))),
            ))).toList()),
            const SizedBox(height: 16),
            // Items grid
            ...List.generate(_shuffledIdxs.length, (si) {
              final i = _shuffledIdxs[si];
              final item = items[i];
              final assigned = _userAnswers[i];
              final answers = rd['answers'] as List<int>;
              final isWrong = _checked && assigned != answers[i];
              final isRight = _checked && assigned == answers[i];
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: isRight ? const Color(0xFF10B981).withValues(alpha: 0.08) :
                         isWrong ? const Color(0xFFEF4444).withValues(alpha: 0.08) : Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: isRight ? const Color(0xFF10B981) :
                         isWrong ? const Color(0xFFEF4444) : const Color(0xFFE5E7EB)),
                ),
                child: Row(children: [
                  Text(item, style: const TextStyle(fontSize: 28)),
                  const SizedBox(width: 10),
                  const Spacer(),
                  ...List.generate(2, (catIdx) => GestureDetector(
                    onTap: _checked ? null : () => setState(() => _userAnswers[i] = catIdx),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      width: 80, height: 36,
                      margin: const EdgeInsets.only(left: 6),
                      decoration: BoxDecoration(
                        color: assigned == catIdx
                            ? (catIdx == 0 ? const Color(0xFFD97706) : const Color(0xFF3B82F6))
                            : const Color(0xFFF3F4F6),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: assigned == catIdx ? Colors.transparent
                            : const Color(0xFFE5E7EB)),
                      ),
                      child: Center(child: Text(
                        catIdx == 0 ? '🐾' : '🍎',
                        style: const TextStyle(fontSize: 20),
                      )),
                    ),
                  )),
                ]),
              );
            }),
            const SizedBox(height: 16),
            if (_checked) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: _correct ? const Color(0xFF10B981).withValues(alpha: 0.1) : const Color(0xFFEF4444).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(_correct ? '✅ All sorted correctly! +15 pts' : '❌ Some are wrong. Try again!',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.outfit(fontWeight: FontWeight.w700, fontSize: 14,
                        color: _correct ? const Color(0xFF10B981) : const Color(0xFFEF4444))),
              ),
              const SizedBox(height: 12),
            ],
            Row(children: [
              Expanded(child: OutlinedButton(
                onPressed: () => setState(_setup),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFFD97706)),
                  foregroundColor: const Color(0xFFD97706),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: Text('Reset', style: GoogleFonts.outfit(fontWeight: FontWeight.w700)),
              )),
              const SizedBox(width: 12),
              Expanded(child: ElevatedButton(
                onPressed: !_userAnswers.any((a) => a == null)
                    ? (!_checked ? _check :
                       (_correct ? () {
                          onCorrect(15, accuracy: 100);
                          setState(() {
                            if (_round < _rounds.length - 1) { _round++; _setup(); } else { onGameOver(); }
                          });
                        } : () => setState(_setup)))
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFD97706), foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  elevation: 0, padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: Text(
                  !_checked ? 'Check' : (_correct ? (_round < _rounds.length - 1 ? 'Next ➜' : 'Finish!') : 'Try Again'),
                  style: GoogleFonts.outfit(fontWeight: FontWeight.w700)),
              )),
            ]),
          ]),
        );
      },
    );
  }
}
