import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:animate_do/animate_do.dart';
import '../../providers/auth_provider.dart';
import '../../providers/language_provider.dart';
import '../../localization/app_localizations.dart';
import '../../database/database_helper.dart';
import '../therapist/child_profile_page.dart';

/// 🩺 Therapist Dashboard — Beautiful home screen with navigation grid
class TherapistDashboard extends StatefulWidget {
  const TherapistDashboard({super.key});

  @override
  State<TherapistDashboard> createState() => _TherapistDashboardState();
}

class _TherapistDashboardState extends State<TherapistDashboard> {
  final _db = DatabaseHelper.instance;
  List<Map<String, dynamic>> _children = [];
  bool _loading = true;

  static const _teal = Color(0xFF43C6AC);
  static const _navy = Color(0xFF191654);

  @override
  void initState() {
    super.initState();
    _loadChildren();
  }

  Future<void> _loadChildren() async {
    setState(() => _loading = true);
    final kids = await _db.getAllTherapyChildren();
    if (mounted) setState(() { _children = kids; _loading = false; });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final userName = auth.currentUser?.fullName ?? 'Therapist';

    return Scaffold(
      backgroundColor: const Color(0xFFF0F4FF),
      body: RefreshIndicator(
        onRefresh: _loadChildren,
        color: _teal,
        child: CustomScrollView(
          slivers: [
            _buildSliverAppBar(userName),
            SliverToBoxAdapter(child: _buildBody()),
          ],
        ),
      ),
    );
  }

  // ── Sliver AppBar ───────────────────────────────────────────────────────────

  SliverAppBar _buildSliverAppBar(String userName) {
    return SliverAppBar(
      expandedHeight: 180,
      pinned: true,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [_teal, _navy],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Container(
                      width: 48, height: 48,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Center(child: Text('🩺', style: TextStyle(fontSize: 24))),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Dr. ${userName.split(' ').first}',
                            style: GoogleFonts.outfit(
                                fontSize: 20, fontWeight: FontWeight.w800, color: Colors.white)),
                        Text(translate('therapist_dashboard'),
                            style: GoogleFonts.inter(fontSize: 13, color: Colors.white70)),
                      ],
                    )),
                    IconButton(
                      icon: const Icon(Icons.settings_outlined, color: Colors.white),
                      onPressed: () => Navigator.pushNamed(context, '/settings'),
                    ),
                  ]),
                  const SizedBox(height: 16),
                  _buildStatsRow(),
                ],
              ),
            ),
          ),
        ),
      ),
      backgroundColor: _navy,
    );
  }

  Widget _buildStatsRow() {
    final total = _children.length;
    final good = _children.where((c) => (c['progress'] as String) == 'Good').length;
    final needsAttn = _children.where((c) => (c['progress'] as String) == 'Needs Attention').length;
    return Row(children: [
      _miniStat('$total', 'Clients'),
      const SizedBox(width: 12),
      _miniStat('$good', 'Improving'),
      const SizedBox(width: 12),
      _miniStat('$needsAttn', 'Need Attn.'),
    ]);
  }

  Widget _miniStat(String value, String label) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(children: [
        Text(value, style: GoogleFonts.outfit(
            fontSize: 22, fontWeight: FontWeight.w800, color: Colors.white)),
        Text(label, style: const TextStyle(fontSize: 11, color: Colors.white70)),
      ]),
    ),
  );

  // ── Body ────────────────────────────────────────────────────────────────────

  Widget _buildBody() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Quick Actions Grid ──
          FadeInDown(
            child: Text(translate('quick_actions'), style: GoogleFonts.outfit(
                fontSize: 18, fontWeight: FontWeight.w800, color: const Color(0xFF1A1A2E))),
          ),
          const SizedBox(height: 12),
          FadeInDown(
            delay: const Duration(milliseconds: 80),
            child: _buildFeatureGrid(),
          ),

          const SizedBox(height: 28),

          // ── Client Profiles ──
          FadeInLeft(
            delay: const Duration(milliseconds: 160),
            child: Row(children: [
              Text(translate('child_profiles'), style: GoogleFonts.outfit(
                  fontSize: 18, fontWeight: FontWeight.w800, color: const Color(0xFF1A1A2E))),
              const Spacer(),
              TextButton.icon(
                onPressed: _showAddChildDialog,
                icon: const Icon(Icons.add, size: 16),
                label: Text(translate('add')),
                style: TextButton.styleFrom(foregroundColor: _teal),
              ),
            ]),
          ),
          const SizedBox(height: 10),
          _loading
              ? const Center(child: CircularProgressIndicator(color: _teal))
              : _children.isEmpty
                  ? _buildEmptyState()
                  : Column(
                      children: _children.asMap().entries.map((e) => FadeInLeft(
                            delay: Duration(milliseconds: 200 + e.key * 70),
                            child: _buildChildCard(e.value),
                          )).toList(),
                    ),
        ],
      ),
    );
  }

  // ── Feature Grid ────────────────────────────────────────────────────────────

  Widget _buildFeatureGrid() {
    final features = [
      _Feature('📊', translate('emotion_analytics'), '/therapist/emotion-analytics', const Color(0xFF43C6AC)),
      _Feature('📅', translate('session_history'), '/therapist/sessions', const Color(0xFF7C4DFF)),
      _Feature('🎯', translate('therapy_goals'), '/therapist/goals', const Color(0xFF00BCD4)),
      _Feature('🔁', translate('replay_library'), '/therapist/replay-library', const Color(0xFFFF9800)),
      _Feature('💡', translate('ai_suggestions'), '/therapist/recommendations', const Color(0xFF43A047)),
      _Feature('📩', translate('parent_messages'), '/therapist/parent-messages', const Color(0xFFE91E63)),
      _Feature('📄', translate('pdf_report'), '/therapist/pdf-report', const Color(0xFF5C6BC0)),
      _Feature('🧠', 'Behavior\nGuide', '/behavior-guide', const Color(0xFF795548)),
    ];

    return GridView.count(
      crossAxisCount: 4,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 10,
      mainAxisSpacing: 10,
      children: features.map((f) => _buildGridCard(f)).toList(),
    );
  }

  Widget _buildGridCard(_Feature f) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, f.route),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(
            color: f.color.withValues(alpha: 0.18),
            blurRadius: 10, offset: const Offset(0, 4),
          )],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 40, height: 40,
              decoration: BoxDecoration(
                color: f.color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(child: Text(f.emoji, style: const TextStyle(fontSize: 20))),
            ),
            const SizedBox(height: 6),
            Text(f.label,
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                    fontSize: 10, fontWeight: FontWeight.w600,
                    color: const Color(0xFF333366), height: 1.2)),
          ],
        ),
      ),
    );
  }

  // ── Child Card ──────────────────────────────────────────────────────────────

  Widget _buildChildCard(Map<String, dynamic> child) {
    final progressStr = (child['progress'] as String?) ?? 'Moderate';
    final accuracy = (child['accuracy'] as double?) ?? 0.0;
    final color = progressStr == 'Good'
        ? const Color(0xFF43A047)
        : progressStr == 'Needs Attention'
            ? const Color(0xFFE53935)
            : const Color(0xFFFF9800);
    final emoji = progressStr == 'Good' ? '👧' : progressStr == 'Needs Attention' ? '👦' : '🧒';

    return GestureDetector(
      onTap: () async {
        await Navigator.push(context, MaterialPageRoute(
          builder: (_) => ChildProfilePage(childId: child['id'] as int),
        ));
        _loadChildren();
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12, offset: const Offset(0, 4),
          )],
        ),
        child: Row(children: [
          Container(
            width: 54, height: 54,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Center(child: Text(emoji, style: const TextStyle(fontSize: 28))),
          ),
          const SizedBox(width: 14),
          Expanded(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Text(child['name'] as String,
                    style: GoogleFonts.outfit(
                        fontSize: 16, fontWeight: FontWeight.w700, color: const Color(0xFF1A1A2E))),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(progressStr, style: TextStyle(
                      fontSize: 11, color: color, fontWeight: FontWeight.w600)),
                ),
              ]),
              const SizedBox(height: 6),
              Text('Age ${child['age']} • Accuracy ${accuracy.toStringAsFixed(0)}%',
                  style: GoogleFonts.inter(fontSize: 12, color: Colors.grey.shade600)),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: accuracy / 100,
                  minHeight: 6,
                  backgroundColor: color.withValues(alpha: 0.15),
                  valueColor: AlwaysStoppedAnimation(color),
                ),
              ),
            ],
          )),
          const SizedBox(width: 8),
          const Icon(Icons.chevron_right_rounded, color: Colors.grey),
        ]),
      ),
    );
  }

  Widget _buildEmptyState() => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(children: [
        const Text('👨‍⚕️', style: TextStyle(fontSize: 48)),
        const SizedBox(height: 12),
        Text('No children assigned yet',
            style: GoogleFonts.outfit(
                fontSize: 16, fontWeight: FontWeight.w600, color: Colors.grey)),
        const SizedBox(height: 6),
        Text('Tap + Add to get started',
            style: GoogleFonts.inter(fontSize: 13, color: Colors.grey.shade400)),
      ]),
    ),
  );

  // ── Add Child Dialog ────────────────────────────────────────────────────────

  void _showAddChildDialog() {
    final nameCtrl = TextEditingController();
    final ageCtrl = TextEditingController();
    final contactCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Add Child', style: GoogleFonts.outfit(fontWeight: FontWeight.w800)),
        content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
          _dialogField(nameCtrl, 'Child name'),
          const SizedBox(height: 10),
          _dialogField(ageCtrl, 'Age', type: TextInputType.number),
          const SizedBox(height: 10),
          _dialogField(contactCtrl, 'Parent contact'),
        ])),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              final name = nameCtrl.text.trim();
              final age = int.tryParse(ageCtrl.text) ?? 0;
              if (name.isEmpty) return;
              await _db.insertTherapyChild({
                'name': name, 'age': age,
                'parent_contact': contactCtrl.text.trim(),
                'start_date': DateTime.now().toIso8601String().substring(0, 10),
                'accuracy': 0.0, 'progress': 'Moderate',
              });
              if (ctx.mounted) Navigator.pop(ctx);
              _loadChildren();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: _teal,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Add', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _dialogField(TextEditingController ctrl, String hint,
      {TextInputType type = TextInputType.text}) =>
      TextField(
        controller: ctrl,
        keyboardType: type,
        decoration: InputDecoration(
          hintText: hint,
          filled: true,
          fillColor: const Color(0xFFF5F5F5),
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        ),
      );
}

// ── Data helper ──────────────────────────────────────────────────────────────

class _Feature {
  final String emoji, label, route;
  final Color color;
  const _Feature(this.emoji, this.label, this.route, this.color);
}
