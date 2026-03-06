import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'basic_game_shell.dart';

/// 🔗 Fluent Matching Game — match left column to right by drawing lines, 15 pts per set
class FluentMatchingGame extends StatefulWidget {
  const FluentMatchingGame({super.key});
  @override
  State<FluentMatchingGame> createState() => _FluentMatchingGameState();
}

class _FluentMatchingGameState extends State<FluentMatchingGame> {
  static const _sets = [
    {'left': ['🍎 Apple','🍌 Banana','🍇 Grapes','🍓 Strawberry'],
     'right': ['Red fruit','Long yellow','Purple bunch','Small red']},
    {'left': ['🐱 Cat','🐶 Dog','🐟 Fish','🐦 Bird'],
     'right': ['Lives in water','Can fly','Meows','Barks']},
    {'left': ['✏️ Pencil','📏 Ruler','✂️ Scissors','📚 Book'],
     'right': ['Measures length','Cuts paper','Reads stories','Writes']},
  ];

  int _setIndex = 0;
  Map<int, int> _matches = {};
  int? _selected;
  bool _checked = false;
  bool _correct = false;

  List<String> _shuffledRight = [];

  @override
  void initState() {
    super.initState();
    _setupSet();
  }

  void _setupSet() {
    final right = List<String>.from(_sets[_setIndex]['right'] as List<String>);
    right.shuffle();
    _shuffledRight = right;
    _matches = {}; _selected = null; _checked = false; _correct = false;
  }

  void _checkAnswers() {
    final left = _sets[_setIndex]['left'] as List<String>;
    final correctRight = _sets[_setIndex]['right'] as List<String>;
    bool allCorrect = true;
    for (int i = 0; i < left.length; i++) {
      if (!_matches.containsKey(i)) { allCorrect = false; break; }
      if (_shuffledRight[_matches[i]!] != correctRight[i]) { allCorrect = false; break; }
    }
    setState(() { _checked = true; _correct = allCorrect; });
  }

  @override
  Widget build(BuildContext context) {
    return BasicGameShell(
      gameTitle: 'Fluent Matching',
      gameEmoji: '🔗',
      pointsPerCorrect: 15,
      accentColor: const Color(0xFF06B6D4),
      gameContent: (ctx, onCorrect, onGameOver) {
        final left = _sets[_setIndex]['left'] as List<String>;
        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(children: [
            Text('Match the correct pairs!',
                style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.w700, color: const Color(0xFF374151))),
            Text('Set ${_setIndex + 1} / ${_sets.length}',
                style: GoogleFonts.inter(fontSize: 13, color: const Color(0xFF9CA3AF))),
            const SizedBox(height: 20),
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              // LEFT column
              Expanded(child: Column(children: List.generate(left.length, (i) {
                final isSelected = _selected == i;
                final isMatched = _matches.containsKey(i);
                return GestureDetector(
                  onTap: () => setState(() => _selected = isSelected ? null : i),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                    decoration: BoxDecoration(
                      color: isSelected ? const Color(0xFF06B6D4).withValues(alpha: 0.15) :
                             isMatched ? const Color(0xFF10B981).withValues(alpha: 0.1) : Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isSelected ? const Color(0xFF06B6D4) :
                               isMatched ? const Color(0xFF10B981) : const Color(0xFFE5E7EB),
                        width: isSelected || isMatched ? 2 : 1,
                      ),
                    ),
                    child: Text(left[i], style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.w700,
                        color: const Color(0xFF374151))),
                  ),
                );
              }))),
              // Arrow in middle
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 24),
                child: Column(children: List.generate(left.length, (_) =>
                    const Padding(padding: EdgeInsets.only(bottom: 22),
                        child: Icon(Icons.trending_flat_rounded, color: Color(0xFF9CA3AF))))),
              ),
              // RIGHT column
              Expanded(child: Column(children: List.generate(_shuffledRight.length, (j) {
                final isMatchedBy = _matches.values.contains(j);
                return GestureDetector(
                  onTap: () {
                    if (_selected == null) return;
                    setState(() {
                      _matches[_selected!] = j;
                      _selected = null;
                    });
                  },
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                    decoration: BoxDecoration(
                      color: isMatchedBy ? const Color(0xFF10B981).withValues(alpha: 0.1) : Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isMatchedBy ? const Color(0xFF10B981) : const Color(0xFFE5E7EB),
                        width: isMatchedBy ? 2 : 1,
                      ),
                    ),
                    child: Text(_shuffledRight[j],
                        style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.w600,
                            color: const Color(0xFF374151))),
                  ),
                );
              }))),
            ]),
            if (_selected != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text('Now tap a right-side item to match',
                    style: GoogleFonts.inter(fontSize: 12, color: const Color(0xFF06B6D4))),
              ),
            if (_checked) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: _correct ? const Color(0xFF10B981).withValues(alpha: 0.1) : const Color(0xFFEF4444).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(_correct ? '✅ All correct! +15 pts' : '❌ Some were wrong! Try again.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.outfit(fontWeight: FontWeight.w700, fontSize: 14,
                        color: _correct ? const Color(0xFF10B981) : const Color(0xFFEF4444))),
              ),
            ],
            const SizedBox(height: 16),
            Row(children: [
              Expanded(child: OutlinedButton(
                onPressed: () => setState(_setupSet),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFF06B6D4)),
                  foregroundColor: const Color(0xFF06B6D4),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: Text('Reset', style: GoogleFonts.outfit(fontWeight: FontWeight.w700)),
              )),
              const SizedBox(width: 12),
              Expanded(child: ElevatedButton(
                onPressed: _matches.length < left.length ? null :
                    (_checked && _correct ? () {
                      onCorrect(15, accuracy: 100);
                      setState(() {
                        if (_setIndex < _sets.length - 1) { _setIndex++; _setupSet(); } else { onGameOver(); }
                      });
                    } : !_checked ? _checkAnswers : () => setState(_setupSet)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF06B6D4), foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  elevation: 0, padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: Text(
                  !_checked ? 'Check' : (_correct ? (_setIndex < _sets.length - 1 ? 'Next ➜' : 'Finish!') : 'Try Again'),
                  style: GoogleFonts.outfit(fontWeight: FontWeight.w700)),
              )),
            ]),
          ]),
        );
      },
    );
  }
}
