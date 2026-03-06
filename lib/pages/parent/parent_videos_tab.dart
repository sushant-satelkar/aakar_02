import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../database/database_helper.dart';
import '../../providers/language_provider.dart';
import '../../localization/app_localizations.dart';

/// 🎥 Parent Videos Tab — YouTube learning library
class ParentVideosTab extends StatefulWidget {
  const ParentVideosTab({super.key});

  @override
  State<ParentVideosTab> createState() => _ParentVideosTabState();
}

class _ParentVideosTabState extends State<ParentVideosTab>
    with SingleTickerProviderStateMixin {
  final _db = DatabaseHelper.instance;
  late TabController _tabCtrl;
  List<String> _savedIds = [];

  static const _purple = Color(0xFF7C4DFF);

  // ── All Videos ────────────────────────────────────────────────────────────
  static const _allVideos = [
    // Understanding Autism
    _Video('RbwRrVw-CRo', 'Autism Spectrum Disorder Explained',
        'Simple explanation of autism and how children experience the world.', 'Understanding Autism'),
    _Video('Ezv85LMFx2E', 'What is Autism? (For Parents)',
        'Helps parents understand the basics of autism spectrum disorder.', 'Understanding Autism'),

    // Meltdown Management
    _Video('KQFhS0O4d0E', 'How to Handle Autism Meltdowns',
        'Practical techniques to calm autistic children during sensory overload.', 'Managing Meltdowns'),
    _Video('KQFhS0O4d0E', 'Autism Meltdown vs Tantrum',
        'Understand the difference between meltdowns and tantrums.', 'Managing Meltdowns'),

    // Communication
    _Video('iE1lH9Bz5b0', 'Helping Autistic Children Communicate',
        'Strategies to improve communication with your child.', 'Communication'),
    _Video('Qn7xH0vH0ZQ', 'Teaching Eye Contact to Autistic Children',
        'Simple exercises parents can practice at home.', 'Communication'),

    // Social Skills
    _Video('YtvP5A5OHpU', 'Teaching Social Skills to Autistic Children',
        'Practical tips to improve interaction and social behaviour.', 'Social Skills'),
    _Video('9n2oY6pF2dA', 'Helping Autistic Children Understand Emotions',
        'Methods to teach emotional recognition at home.', 'Social Skills'),

    // Daily Routines
    _Video('F9Y1Yx7W4Yg', 'Creating Daily Routines for Autistic Children',
        'Helps parents structure predictable daily routines.', 'Daily Routines'),
    _Video('K2P4Ed6G3gw', 'How Visual Schedules Help Autistic Kids',
        'Visual routine techniques used in therapy.', 'Daily Routines'),

    // Parent Support
    _Video('O9V9d7q4C9Q', 'Parenting a Child with Autism — Tips',
        'Emotional and practical advice for parents.', 'Parent Support'),
    _Video('H9h3Y7jz7s8', 'Self Care for Parents of Autistic Children',
        'Helps parents manage stress and maintain balance.', 'Parent Support'),
  ];

  static const _categories = [
    'All',
    'Understanding Autism',
    'Managing Meltdowns',
    'Communication',
    'Social Skills',
    'Daily Routines',
    'Parent Support',
  ];

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: _categories.length, vsync: this);
    _loadSaved();
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadSaved() async {
    final rows = await _db.getSavedVideos();
    if (mounted) {
      setState(() => _savedIds = rows.map((r) => r['video_id'] as String).toList());
    }
  }

  Future<void> _toggleSave(_Video v) async {
    await _db.toggleSaveVideo({'id': v.id, 'title': v.title, 'category': v.category});
    await _loadSaved();
  }

  Future<void> _openYouTube(_Video v) async {
    await _db.addToWatchHistory(v.id, v.title);
    final uri = Uri.parse('https://www.youtube.com/watch?v=${v.id}');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Category tab bar
        Container(
          color: Colors.white,
          child: TabBar(
            controller: _tabCtrl,
            isScrollable: true,
            labelColor: _purple,
            unselectedLabelColor: Colors.grey,
            indicatorColor: _purple,
            labelStyle: GoogleFonts.outfit(
                fontSize: 13, fontWeight: FontWeight.w700),
            tabs: _categories.map((c) => Tab(text: c)).toList(),
          ),
        ),
        // Video list
        Expanded(
          child: TabBarView(
            controller: _tabCtrl,
            children: _categories.map((cat) {
              final videos = cat == 'All'
                  ? _allVideos
                  : _allVideos.where((v) => v.category == cat).toList();
              return _buildVideoList(videos);
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildVideoList(List<_Video> videos) {
    context.watch<LanguageProvider>(); // rebuild on language change
    final savedVideos = _allVideos
        .where((v) => _savedIds.contains(v.id))
        .toList();
    final showSaved = _tabCtrl.index == 0 && savedVideos.isNotEmpty;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (showSaved) ...[          Text(translate('saved_videos'),
              style: GoogleFonts.outfit(
                  fontSize: 15, fontWeight: FontWeight.w800,
                  color: const Color(0xFF1A1A2E))),
          const SizedBox(height: 10),
          ...savedVideos.map((v) => _videoCard(v)),
          const SizedBox(height: 20),
          Text(translate('all_videos'),
              style: GoogleFonts.outfit(
                  fontSize: 15, fontWeight: FontWeight.w800,
                  color: const Color(0xFF1A1A2E))),
          const SizedBox(height: 10),
        ],
        ...videos.map((v) => _videoCard(v)),
      ],
    );
  }

  Widget _videoCard(_Video v) {
    final isSaved = _savedIds.contains(v.id);
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 2,
      shadowColor: Colors.black12,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Thumbnail
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            child: Stack(
              children: [
                Image.network(
                  'https://img.youtube.com/vi/${v.id}/mqdefault.jpg',
                  width: double.infinity,
                  height: 160,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    height: 160,
                    color: Colors.grey.shade200,
                    child: const Center(
                        child: Icon(Icons.play_circle_outline,
                            size: 48, color: Colors.grey)),
                  ),
                ),
                // Play overlay
                Positioned.fill(
                  child: GestureDetector(
                    onTap: () => _openYouTube(v),
                    child: Container(
                      color: Colors.black.withValues(alpha: 0.15),
                      child: const Center(
                        child: Icon(Icons.play_circle_filled_rounded,
                            size: 54, color: Colors.white),
                      ),
                    ),
                  ),
                ),
                // Category chip
                Positioned(
                  top: 8, left: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: _purple.withValues(alpha: 0.85),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(v.category,
                        style: const TextStyle(
                            fontSize: 10,
                            color: Colors.white,
                            fontWeight: FontWeight.w600)),
                  ),
                ),
              ],
            ),
          ),
          // Info + buttons
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(v.title,
                  style: GoogleFonts.outfit(
                      fontSize: 14, fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text(v.description,
                  style: const TextStyle(
                      fontSize: 12, color: Colors.grey, height: 1.4)),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _openYouTube(v),
                    icon: const Icon(Icons.play_arrow_rounded, size: 18),
                    label: Text(translate('watch')),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _purple,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      elevation: 0,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                IconButton(
                  onPressed: () => _toggleSave(v),
                  icon: Icon(
                    isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                    color: isSaved ? _purple : Colors.grey,
                  ),
                  tooltip: isSaved ? 'Unsave' : 'Save',
                ),
              ]),
            ]),
          ),
        ],
      ),
    );
  }
}

// ── Data model ─────────────────────────────────────────────────────────────

class _Video {
  final String id, title, description, category;
  const _Video(this.id, this.title, this.description, this.category);
}
