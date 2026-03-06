import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'basic_game_shell.dart';

/// 🔤 Spellings Game — unscramble the word, 15 pts per correct word
class SpellingsGame extends StatefulWidget {
  const SpellingsGame({super.key});
  @override
  State<SpellingsGame> createState() => _SpellingsGameState();
}

class _SpellingsGameState extends State<SpellingsGame> {
  static const _words = ['CAT', 'DOG', 'SUN', 'BUS', 'HAT', 'CUP', 'MAP', 'FAN'];
  final _rng = Random();
  int _index = 0;
  List<String> _scrambled = [];
  List<String?> _answer = [];
  List<bool> _used = [];

  @override
  void initState() {
    super.initState();
    _setupRound();
  }

  void _setupRound() {
    final word = _words[_index];
    _scrambled = word.split('')..shuffle(_rng);
    _answer = List.filled(word.length, null);
    _used = List.filled(word.length, false);
  }

  @override
  Widget build(BuildContext context) {
    return BasicGameShell(
      gameTitle: 'Spellings',
      gameEmoji: '🔤',
      pointsPerCorrect: 15,
      accentColor: const Color(0xFF8B5CF6),
      gameContent: (ctx, onCorrect, onGameOver) {
        final word = _words[_index];
        final isComplete = !_answer.contains(null);
        final isCorrect = isComplete && _answer.join() == word;
        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(children: [
            const SizedBox(height: 8),
            Text('Unscramble the word!',
                style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.w700, color: const Color(0xFF374151))),
            Text('Word ${_index + 1} / ${_words.length}',
                style: GoogleFonts.inter(fontSize: 13, color: const Color(0xFF9CA3AF))),
            const SizedBox(height: 32),
            // Answer boxes
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(word.length, (i) => GestureDetector(
                onTap: () {
                  if (_answer[i] != null) {
                    setState(() {
                      final idx = _scrambled.indexOf(_answer[i]!);
                      // Find correct index in used to unmark
                      final usedIdx = _scrambled.indexWhere((l) => l == _answer[i] && _used[_scrambled.indexWhere((x) => x == _answer[i] && _used[_scrambled.indexOf(x)])]);
                      _used[_scrambled.indexOf(_answer[i]!)] = false;
                      _answer[i] = null;
                    });
                  }
                },
                child: Container(
                  width: 52, height: 62,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    color: _answer[i] != null ? const Color(0xFF8B5CF6).withValues(alpha: 0.12) : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isComplete
                          ? (isCorrect ? const Color(0xFF10B981) : const Color(0xFFEF4444))
                          : const Color(0xFF8B5CF6).withValues(alpha: 0.4),
                      width: 2,
                    ),
                  ),
                  child: Center(child: Text(_answer[i] ?? '',
                      style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: Color(0xFF8B5CF6)))),
                ),
              )),
            ),
            const SizedBox(height: 32),
            // Scrambled letters
            Wrap(
              spacing: 12, runSpacing: 12,
              alignment: WrapAlignment.center,
              children: List.generate(_scrambled.length, (i) => GestureDetector(
                onTap: _used[i] ? null : () {
                  final emptyIdx = _answer.indexOf(null);
                  if (emptyIdx >= 0) {
                    setState(() {
                      _answer[emptyIdx] = _scrambled[i];
                      _used[i] = true;
                    });
                  }
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 56, height: 64,
                  decoration: BoxDecoration(
                    color: _used[i] ? const Color(0xFFF3F4F6) : Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: _used[i] ? const Color(0xFFE5E7EB) : const Color(0xFF8B5CF6), width: 1.5),
                    boxShadow: _used[i] ? null : [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 6)],
                  ),
                  child: Center(child: Text(_scrambled[i],
                      style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900,
                          color: _used[i] ? const Color(0xFFD1D5DB) : const Color(0xFF374151)))),
                ),
              )),
            ),
            const SizedBox(height: 32),
            if (isComplete) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isCorrect ? const Color(0xFF10B981).withValues(alpha: 0.1) : const Color(0xFFEF4444).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(isCorrect ? '✅ Correct! +15 pts' : '❌ Not quite! The word is "$word"',
                    style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w700,
                        color: isCorrect ? const Color(0xFF10B981) : const Color(0xFFEF4444))),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  onCorrect(isCorrect ? 15 : 0, accuracy: isCorrect ? 100 : 0);
                  setState(() {
                    if (_index < _words.length - 1) { _index++; _setupRound(); } else { onGameOver(); }
                  });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF8B5CF6), foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  elevation: 0, padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                ),
                child: Text(_index < _words.length - 1 ? 'Next Word ➜' : 'Finish!',
                    style: GoogleFonts.outfit(fontWeight: FontWeight.w700, fontSize: 16)),
              ),
            ] else
              OutlinedButton(
                onPressed: () => setState(_setupRound),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFF8B5CF6)),
                  foregroundColor: const Color(0xFF8B5CF6),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
                ),
                child: Text('Reset', style: GoogleFonts.outfit(fontWeight: FontWeight.w700)),
              ),
          ]),
        );
      },
    );
  }
}
