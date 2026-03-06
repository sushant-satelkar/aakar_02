import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// 🟢 BasicGamesPage — 2-column grid of all 12 basic games
class BasicGamesPage extends StatelessWidget {
  const BasicGamesPage({super.key});

  static const _games = [
    _BasicGameInfo(
      title: 'Letter Tracing',
      description: 'Trace letters with your finger',
      emoji: '✏️',
      points: 5,
      color: Color(0xFF6366F1),
      route: '/basic-letter-tracing',
    ),
    _BasicGameInfo(
      title: 'Upper & Lowercase',
      description: 'Match capital to small letters',
      emoji: '🔡',
      points: 10,
      color: Color(0xFF10B981),
      route: '/basic-uppercase-lowercase',
    ),
    _BasicGameInfo(
      title: 'Flash Cards',
      description: 'Learn words with picture cards',
      emoji: '🃏',
      points: 5,
      color: Color(0xFFF59E0B),
      route: '/basic-flash-cards',
    ),
    _BasicGameInfo(
      title: 'Spellings',
      description: 'Unscramble letters to spell words',
      emoji: '🔤',
      points: 15,
      color: Color(0xFF8B5CF6),
      route: '/basic-spellings',
    ),
    _BasicGameInfo(
      title: 'Jigsaw',
      description: 'Slide tiles to solve the puzzle',
      emoji: '🧩',
      points: 20,
      color: Color(0xFF3B82F6),
      route: '/basic-jigsaw',
    ),
    _BasicGameInfo(
      title: 'Maze',
      description: 'Navigate through the maze',
      emoji: '🌀',
      points: 15,
      color: Color(0xFFEF4444),
      route: '/basic-maze',
    ),
    _BasicGameInfo(
      title: 'Block Designs',
      description: 'Recreate the block pattern',
      emoji: '🟦',
      points: 20,
      color: Color(0xFFF97316),
      route: '/basic-block-designs',
    ),
    _BasicGameInfo(
      title: 'Patterns',
      description: 'Complete the repeating pattern',
      emoji: '🔷',
      points: 15,
      color: Color(0xFF14B8A6),
      route: '/basic-patterns',
    ),
    _BasicGameInfo(
      title: 'Match Pictures',
      description: 'Find matching picture pairs',
      emoji: '🖼️',
      points: 10,
      color: Color(0xFFEC4899),
      route: '/basic-match-pictures',
    ),
    _BasicGameInfo(
      title: 'Fluent Matching',
      description: 'Match words to their meanings',
      emoji: '🔗',
      points: 15,
      color: Color(0xFF06B6D4),
      route: '/basic-fluent-matching',
    ),
    _BasicGameInfo(
      title: 'Puzzle Frame',
      description: 'Place pieces into the frame',
      emoji: '🟩',
      points: 20,
      color: Color(0xFF7C3AED),
      route: '/basic-puzzle-frame',
    ),
    _BasicGameInfo(
      title: 'Sorting',
      description: 'Sort items into categories',
      emoji: '📊',
      points: 15,
      color: Color(0xFFD97706),
      route: '/basic-sorting',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.85,
      ),
      itemCount: _games.length,
      itemBuilder: (_, i) => _BasicGameCard(game: _games[i]),
    );
  }
}

class _BasicGameCard extends StatelessWidget {
  final _BasicGameInfo game;
  const _BasicGameCard({required this.game});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, game.route),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 12,
                offset: const Offset(0, 4)),
          ],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Header with gradient + emoji
          Container(
            width: double.infinity,
            height: 90,
            decoration: BoxDecoration(
              color: game.color.withValues(alpha: 0.1),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Stack(children: [
              Center(child: Text(game.emoji, style: const TextStyle(fontSize: 48))),
              // Points badge top-right
              Positioned(
                top: 10, right: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: game.color,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text('+${game.points} pts',
                      style: GoogleFonts.outfit(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: Colors.white)),
                ),
              ),
            ]),
          ),
          // Content
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(game.title,
                    style: GoogleFonts.outfit(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF1E1E2E)),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
                const SizedBox(height: 4),
                Text(game.description,
                    style: GoogleFonts.inter(
                        fontSize: 11,
                        color: const Color(0xFF6B7280),
                        height: 1.3),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis),
                const Spacer(),
                Row(children: [
                  Container(
                    width: 6, height: 6,
                    decoration: BoxDecoration(
                      color: game.color,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text('Basic', style: GoogleFonts.inter(
                      fontSize: 10, fontWeight: FontWeight.w600, color: game.color)),
                  const Spacer(),
                  Icon(Icons.play_arrow_rounded, color: game.color, size: 18),
                ]),
              ]),
            ),
          ),
        ]),
      ),
    );
  }
}

class _BasicGameInfo {
  final String title, description, emoji, route;
  final int points;
  final Color color;
  const _BasicGameInfo({
    required this.title,
    required this.description,
    required this.emoji,
    required this.route,
    required this.points,
    required this.color,
  });
}
