import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'basic_game_shell.dart';

/// 🖼️ Match Identical Pictures — find the pair, 10 pts per correct match
class MatchPicturesGame extends StatefulWidget {
  const MatchPicturesGame({super.key});
  @override
  State<MatchPicturesGame> createState() => _MatchPicturesGameState();
}

class _MatchPicturesGameState extends State<MatchPicturesGame> {
  static const _emojis = ['🍎','🍌','🐱','🐶','⭐','🌈','🦋','🐸'];
  final _rng = Random();

  List<_Card> _cards = [];
  int? _firstIdx;
  bool _checking = false;
  int _matched = 0;
  int _round = 0;

  @override
  void initState() {
    super.initState();
    _setupRound();
  }

  void _setupRound() {
    final picked = (_emojis.toList()..shuffle(_rng)).take(6).toList();
    final all = [...picked, ...picked];
    all.shuffle(_rng);
    _cards = all.asMap().entries.map((e) => _Card(id: e.key, emoji: e.value)).toList();
    _firstIdx = null; _matched = 0; _checking = false;
  }

  void _tap(int i, BuildContext ctx, void Function(int, {double accuracy}) onCorrect, VoidCallback onGameOver) async {
    if (_checking || _cards[i].matched || _cards[i].flipped) return;
    setState(() => _cards[i].flipped = true);

    if (_firstIdx == null) {
      _firstIdx = i;
      return;
    }
    final first = _firstIdx!;
    _firstIdx = null;
    _checking = true;

    await Future.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;

    if (_cards[first].emoji == _cards[i].emoji) {
      setState(() {
        _cards[first].matched = true;
        _cards[i].matched = true;
        _matched++;
        _checking = false;
      });
      onCorrect(10, accuracy: 100);
      if (_matched == 6) {
        await Future.delayed(const Duration(milliseconds: 400));
        if (!mounted) return;
        if (_round < 2) {
          setState(() { _round++; _setupRound(); });
        } else {
          onGameOver();
        }
      }
    } else {
      setState(() {
        _cards[first].flipped = false;
        _cards[i].flipped = false;
        _checking = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return BasicGameShell(
      gameTitle: 'Match Pictures',
      gameEmoji: '🖼️',
      pointsPerCorrect: 10,
      accentColor: const Color(0xFFEC4899),
      gameContent: (ctx, onCorrect, onGameOver) {
        return Column(children: [
          const SizedBox(height: 16),
          Text('Find matching pairs!',
              style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.w700, color: const Color(0xFF374151))),
          Text('Round ${_round + 1} / 3 — $_matched / 6 pairs found',
              style: GoogleFonts.inter(fontSize: 13, color: const Color(0xFF9CA3AF))),
          const SizedBox(height: 20),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4, crossAxisSpacing: 8, mainAxisSpacing: 8),
                itemCount: _cards.length,
                itemBuilder: (_, i) {
                  final card = _cards[i];
                  return GestureDetector(
                    onTap: () => _tap(i, ctx, onCorrect, onGameOver),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      decoration: BoxDecoration(
                        color: card.matched
                            ? const Color(0xFF10B981).withValues(alpha: 0.15)
                            : card.flipped ? Colors.white : const Color(0xFFEC4899),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: card.matched
                              ? const Color(0xFF10B981)
                              : card.flipped ? const Color(0xFFEC4899).withValues(alpha: 0.4) : Colors.transparent,
                          width: 2,
                        ),
                        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 4)],
                      ),
                      child: Center(child: card.flipped || card.matched
                          ? Text(card.emoji, style: const TextStyle(fontSize: 28))
                          : const Icon(Icons.help_outline_rounded, color: Colors.white, size: 28)),
                    ),
                  );
                },
              ),
            ),
          ),
        ]);
      },
    );
  }
}

class _Card {
  final int id;
  final String emoji;
  bool flipped;
  bool matched;
  _Card({required this.id, required this.emoji, this.flipped = false, this.matched = false});
}
