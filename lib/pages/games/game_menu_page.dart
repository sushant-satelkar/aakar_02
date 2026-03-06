import 'package:flutter/material.dart';

import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../theme.dart';
import '../../providers/game_provider.dart';
import '../../widgets/aakar_widgets.dart';
import 'basic/basic_games_page.dart';

/// 🎮 Game Menu Page — tabbed hub: Basic Games | Advance Games
///
/// Basic Games → 12 foundational learning games
/// Advance Games → existing emotional/cognitive games
class GameMenuPage extends StatelessWidget {
  const GameMenuPage({super.key});

  @override
  Widget build(BuildContext context) {
    final gameProvider = context.watch<GameProvider>();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
              ),
              child: const Icon(Icons.arrow_back_rounded, size: 20),
            ),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            'Play & Learn 🎮',
            style: GoogleFonts.outfit(fontWeight: FontWeight.w700),
          ),
          centerTitle: true,
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(120),
            child: Column(children: [
              // ── Stats Bar ──────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: _buildStatsBar(context, gameProvider),
              ),
              // ── Tab Selector ───────────────────────────
              Container(
                margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                height: 46,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: TabBar(
                  indicator: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  indicatorSize: TabBarIndicatorSize.tab,
                  labelStyle: GoogleFonts.outfit(
                      fontSize: 14, fontWeight: FontWeight.w800),
                  unselectedLabelStyle: GoogleFonts.outfit(
                      fontSize: 14, fontWeight: FontWeight.w600),
                  labelColor: Colors.white,
                  unselectedLabelColor:
                      Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.65),
                  dividerColor: Colors.transparent,
                  tabs: const [
                    Tab(text: '🟢  Basic Games'),
                    Tab(text: '🔵  Advance'),
                  ],
                ),
              ),
            ]),
          ),
        ),
        body: Container(
          color: Theme.of(context).scaffoldBackgroundColor,
          child: SafeArea(
            child: TabBarView(
              physics: const BouncingScrollPhysics(),
              children: [
                // ── TAB 1: Basic Games ─────────────────────
                const BasicGamesPage(),
                // ── TAB 2: Advance Games ───────────────────
                _AdvanceGamesSection(gameProvider: gameProvider),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatsBar(BuildContext context, GameProvider gameProvider) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem(context, '🏆', 'Level ${gameProvider.level}', 'LEVEL'),
          Container(height: 40, width: 1, color: Theme.of(context).colorScheme.outlineVariant),
          _buildStatItem(context, '⭐', '${gameProvider.totalXP}', 'XP'),
          Container(height: 40, width: 1, color: Theme.of(context).colorScheme.outlineVariant),
          _buildStatItem(context, '🔥', '${gameProvider.dailyStreak} Days', 'STREAK'),
        ],
      ),
    );
  }

  Widget _buildStatItem(BuildContext context, String emoji, String value, String label) {
    return Column(children: [
      Row(children: [
        Text(emoji, style: const TextStyle(fontSize: 20)),
        const SizedBox(width: 6),
        Text(value, style: GoogleFonts.outfit(
            fontSize: 18, fontWeight: FontWeight.w700,
            color: Theme.of(context).colorScheme.onSurface)),
      ]),
      const SizedBox(height: 2),
      Text(label, style: GoogleFonts.inter(
          fontSize: 10, fontWeight: FontWeight.w600,
          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
          letterSpacing: 1)),
    ]);
  }
}

// ─── Advance Games Section ────────────────────────────────────────────────────

class _AdvanceGamesSection extends StatelessWidget {
  final GameProvider gameProvider;
  const _AdvanceGamesSection({required this.gameProvider});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Info banner
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              gradient: AppColors.tealGradient,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(children: [
              const Text('🔵', style: TextStyle(fontSize: 24)),
              const SizedBox(width: 10),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Advance Games', style: GoogleFonts.outfit(
                    fontWeight: FontWeight.w800, color: Colors.white, fontSize: 15)),
                Text('Emotional & cognitive challenges · 30–50 pts',
                    style: GoogleFonts.inter(fontSize: 12,
                        color: Colors.white.withValues(alpha: 0.85))),
              ])),
            ]),
          ),

          // 🎮 Face Emotion Game
          _buildAdvanceCard(context,
            emoji: '😊😢', title: 'Face Emotion Game',
            description: 'Guess the emotion from faces',
            xpReward: 40, difficulty: 2, bestScore: gameProvider.highScore('face_emotion'),
            gradient: AppColors.purpleGradient, route: '/face-game',
          ),
          const SizedBox(height: 12),

          // 🧠 Memory Match
          _buildAdvanceCard(context,
            emoji: '🧠🃏', title: 'Memory Match',
            description: 'Find matching emotions',
            xpReward: 50, difficulty: 2, bestScore: gameProvider.highScore('memory_match'),
            gradient: AppColors.tealGradient, route: '/memory-game',
          ),
          const SizedBox(height: 12),

          // 📖 Scenario Quiz
          _buildAdvanceCard(context,
            emoji: '📖✨', title: 'Scenario Quiz',
            description: 'What would you feel?',
            xpReward: 35, difficulty: 1, bestScore: gameProvider.highScore('scenario_quiz'),
            gradient: AppColors.sunsetGradient, route: '/scenario-game',
          ),
          const SizedBox(height: 12),

          // 🧘 Zen Zone
          _buildAdvanceCard(context,
            emoji: '🧘‍♀️🌿', title: 'Zen Zone',
            description: 'Breathe & Ground yourself.',
            xpReward: 30, difficulty: 0,
            gradient: AppColors.mintGradient, route: '/zen-zone',
          ),
          const SizedBox(height: 12),

          // 📓 Mood Journal
          _buildAdvanceCard(context,
            emoji: '📓✍️', title: 'Mood Journal',
            description: 'Track your feelings daily.',
            xpReward: 30, difficulty: 0,
            gradient: AppColors.warmGradient, route: '/mood-journal',
          ),
          const SizedBox(height: 12),

          // 🎨 Draw Feelings
          _buildAdvanceCard(context,
            emoji: '🎨🖌️', title: 'Draw Feelings',
            description: 'Express yourself with art.',
            xpReward: 30, difficulty: 0,
            gradient: AppColors.storyGradient, route: '/drawing',
          ),
          const SizedBox(height: 12),

          // 📚 Social Stories
          _buildAdvanceCard(context,
            emoji: '📚🎭', title: 'Social Stories',
            description: 'Learn social skills.',
            xpReward: 40, difficulty: 1,
            gradient: AppColors.calmGradient, route: '/social-stories',
          ),
          const SizedBox(height: 12),

          // 🏆 Kindness Quests
          _buildAdvanceCard(context,
            emoji: '🏆✨', title: 'Kindness Quests',
            description: 'Real-world missions.',
            xpReward: 35, difficulty: 1,
            gradient: AppColors.goldGradient, route: '/kindness-quests',
          ),
          const SizedBox(height: 12),

          // 🎤 Voice Emotion Game (Locked)
          _buildAdvanceCard(context,
            emoji: '🎤🎵', title: 'Voice Emotion Game',
            description: 'Guess emotions from voice',
            xpReward: 50, difficulty: 3, isLocked: true,
            gradient: AppColors.mintGradient, route: '/voice-game',
          ),
          const SizedBox(height: 12),

          // 🏆 My Rewards
          _buildAdvanceCard(context,
            emoji: '🏆⭐', title: 'My Rewards',
            description: 'View badges & trophies',
            unlockedBadges: gameProvider.badges.length,
            gradient: AppColors.warmGradient, route: '/rewards',
          ),

          const SizedBox(height: 16),
          _buildTipsCard(),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildAdvanceCard(
    BuildContext context, {
    required String emoji,
    required String title,
    required String description,
    int? xpReward,
    int? difficulty,
    int? bestScore,
    int? unlockedBadges,
    bool isLocked = false,
    required LinearGradient gradient,
    required String route,
  }) {
    final cardColor = Theme.of(context).colorScheme.surfaceContainerHighest;
    final borderColor = isLocked
        ? Theme.of(context).colorScheme.outlineVariant
        : gradient.colors.first.withValues(alpha: 0.5);

    return GestureDetector(
      onTap: isLocked ? null : () => Navigator.pushNamed(context, route),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(AppRadius.card),
          border: Border.all(color: borderColor, width: 1.5),
          boxShadow: isLocked
              ? null
              : [BoxShadow(
                  color: gradient.colors.first.withValues(alpha: 0.15),
                  blurRadius: 16, offset: const Offset(0, 6))],
        ),
        child: Row(children: [
          // Emoji badge
          Container(
            width: 64, height: 64,
            decoration: BoxDecoration(
              gradient: isLocked ? null : gradient,
              color: isLocked ? Theme.of(context).colorScheme.surfaceContainerHighest : null,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Center(child: Text(
              emoji.length > 2 ? emoji.substring(0, 2) : emoji,
              style: TextStyle(fontSize: 26, color: isLocked ? Colors.grey : Colors.white),
            )),
          ),
          const SizedBox(width: 14),
          // Content
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text(title, style: GoogleFonts.outfit(
                  fontSize: 15, fontWeight: FontWeight.w700,
                  color: isLocked ? Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.4)
                      : Theme.of(context).colorScheme.onSurface))),
              if (isLocked)
                _tag('🔒 Soon', AppColors.textMuted),
              if (xpReward != null && !isLocked)
                _tag('+$xpReward XP', AppColors.gold),
            ]),
            const SizedBox(height: 4),
            Text(isLocked ? '🔜 Coming Soon!' : description,
                style: GoogleFonts.inter(fontSize: 12,
                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.65),
                    fontStyle: isLocked ? FontStyle.italic : FontStyle.normal)),
            if (bestScore != null && bestScore > 0) ...[
              const SizedBox(height: 6),
              Text('🎯 Best: $bestScore', style: GoogleFonts.inter(
                  fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textSecondary)),
            ],
            if (unlockedBadges != null) ...[
              const SizedBox(height: 4),
              Text('🏅 $unlockedBadges Unlocked', style: GoogleFonts.inter(
                  fontSize: 13, fontWeight: FontWeight.w600, color: gradient.colors.first)),
            ],
          ])),
          if (!isLocked)
            Icon(Icons.chevron_right_rounded, color: gradient.colors.first, size: 26),
        ]),
      ),
    );
  }

  Widget _tag(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Text(label, style: GoogleFonts.inter(
          fontSize: 11, fontWeight: FontWeight.w700, color: color)),
    );
  }

  Widget _buildTipsCard() {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Row(children: [
        Container(
          width: 48, height: 48,
          decoration: BoxDecoration(
            gradient: AppColors.primaryGradient,
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: const Center(child: Text('💡', style: TextStyle(fontSize: 24))),
        ),
        const SizedBox(width: 14),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Pro Tip', style: GoogleFonts.outfit(
              fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
          const SizedBox(height: 4),
          Text('Accuracy > 90% earns a bonus +10 XP! 🔥',
              style: GoogleFonts.inter(fontSize: 12, color: AppColors.textSecondary)),
        ])),
      ]),
    );
  }
}
