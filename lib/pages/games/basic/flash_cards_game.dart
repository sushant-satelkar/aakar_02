import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'basic_game_shell.dart';

/// 🃏 Flash Cards Game — 5 pts per correct answer
class FlashCardsGame extends StatefulWidget {
  const FlashCardsGame({super.key});
  @override
  State<FlashCardsGame> createState() => _FlashCardsGameState();
}

class _FlashCardsGameState extends State<FlashCardsGame> {
  static const _cards = [
    {'word': 'Apple', 'emoji': '🍎'},
    {'word': 'Ball', 'emoji': '⚽'},
    {'word': 'Cat', 'emoji': '🐱'},
    {'word': 'Dog', 'emoji': '🐶'},
    {'word': 'Elephant', 'emoji': '🐘'},
    {'word': 'Fish', 'emoji': '🐟'},
    {'word': 'Grapes', 'emoji': '🍇'},
    {'word': 'House', 'emoji': '🏠'},
  ];
  final _rng = Random();
  int _index = 0;
  bool _revealed = false;
  List<Map<String,String>> _shuffled = [];

  @override
  void initState() {
    super.initState();
    _shuffled = List.from(_cards)..shuffle(_rng);
  }

  @override
  Widget build(BuildContext context) {
    return BasicGameShell(
      gameTitle: 'Flash Cards',
      gameEmoji: '🃏',
      pointsPerCorrect: 5,
      accentColor: const Color(0xFFF59E0B),
      gameContent: (ctx, onCorrect, onGameOver) {
        final card = _shuffled[_index];
        return Column(children: [
          const SizedBox(height: 16),
          Text('What is this?',
              style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.w800, color: const Color(0xFF374151))),
          const SizedBox(height: 6),
          Text('Card ${_index + 1} / ${_shuffled.length}',
              style: GoogleFonts.inter(fontSize: 13, color: const Color(0xFF9CA3AF))),
          const SizedBox(height: 32),
          GestureDetector(
            onTap: () => setState(() => _revealed = !_revealed),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: double.infinity, height: 220,
              margin: const EdgeInsets.symmetric(horizontal: 24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [const Color(0xFFF59E0B), const Color(0xFFFBBF24)],
                  begin: Alignment.topLeft, end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [BoxShadow(color: const Color(0xFFF59E0B).withValues(alpha: 0.4), blurRadius: 20, offset: const Offset(0, 8))],
              ),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Text(card['emoji']!, style: const TextStyle(fontSize: 72)),
                if (_revealed) ...[
                  const SizedBox(height: 12),
                  Text(card['word']!, style: GoogleFonts.outfit(
                      fontSize: 28, fontWeight: FontWeight.w900, color: Colors.white)),
                ] else
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text('Tap to reveal!', style: GoogleFonts.inter(
                        fontSize: 14, color: Colors.white.withValues(alpha: 0.8))),
                  ),
              ]),
            ),
          ),
          const SizedBox(height: 32),
          if (_revealed)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(children: [
                Expanded(child: OutlinedButton(
                  onPressed: () {
                    onCorrect(0, accuracy: 0);
                    _nextCard(onGameOver);
                  },
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFFEF4444)),
                    foregroundColor: const Color(0xFFEF4444),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: Text("Didn't know", style: GoogleFonts.outfit(fontWeight: FontWeight.w700)),
                )),
                const SizedBox(width: 12),
                Expanded(child: ElevatedButton(
                  onPressed: () {
                    onCorrect(5, accuracy: 100);
                    _nextCard(onGameOver);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF10B981),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: Text('I knew it! ✅', style: GoogleFonts.outfit(fontWeight: FontWeight.w700)),
                )),
              ]),
            )
          else
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text('Tap the card to see the answer',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.inter(fontSize: 14, color: const Color(0xFF9CA3AF))),
            ),
        ]);
      },
    );
  }

  void _nextCard(VoidCallback onGameOver) {
    setState(() {
      _revealed = false;
      if (_index < _shuffled.length - 1) { _index++; } else { onGameOver(); }
    });
  }
}
