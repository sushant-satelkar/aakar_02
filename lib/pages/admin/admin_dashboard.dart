import 'dart:developer' as developer;
import 'package:flutter/material.dart';

import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../models/emotion_log_model.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../repositories/admin_repository.dart';

/// 🛡️ AdminDashboard — System monitoring & user management screen
///
/// Only accessible to users with role == 'admin'.
/// Back button and logout both clear the navigation stack → /login.
class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  final AdminRepository _repo = AdminRepository();

  // ── State ─────────────────────────────────────────────────────────────────
  bool _isLoading = true;

  Map<String, int> _roleCounts = {};
  int _totalLogs = 0;
  List<UserModel> _users = [];
  List<EmotionLog> _emotionLogs = [];

  // ── Role display config ───────────────────────────────────────────────────
  static const _roleConfig = [
    _RoleCard('child',     'Children',   Icons.child_care_rounded,        Color(0xFF3B82F6)),
    _RoleCard('parent',    'Parents',    Icons.family_restroom_rounded,   Color(0xFF10B981)),
    _RoleCard('teacher',   'Teachers',   Icons.school_rounded,            Color(0xFFF59E0B)),
    _RoleCard('therapist', 'Therapists', Icons.medical_services_rounded,  Color(0xFF8B5CF6)),
  ];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  // ── Data Loading ─────────────────────────────────────────────────────────

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final results = await Future.wait([
        _repo.getUserCountByRole(),
        _repo.getTotalEmotionLogs(),
        _repo.getAllUsers(),
        _repo.getAllEmotionLogs(),
      ]);
      if (!mounted) return;
      setState(() {
        _roleCounts     = results[0] as Map<String, int>;
        _totalLogs      = results[1] as int;
        _users          = results[2] as List<UserModel>;
        _emotionLogs    = results[3] as List<EmotionLog>;
        _isLoading      = false;
      });
    } catch (e) {
      developer.log('❌ AdminDashboard._loadData: $e', name: 'AdminDashboard');
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteUser(UserModel user) async {
    final confirmed = await _showDeleteDialog(user);
    if (!confirmed || !mounted) return;

    // Capture messenger before async gap
    final messenger = ScaffoldMessenger.of(context);
    try {
      await _repo.deleteUser(user.id!);
      if (!mounted) return;
      setState(() => _users.removeWhere((u) => u.id == user.id));
      // Refresh counts
      final counts = await _repo.getUserCountByRole();
      if (mounted) setState(() => _roleCounts = counts);

      messenger.showSnackBar(SnackBar(
        content: Text('${user.name} removed successfully',
            style: GoogleFonts.inter(color: Colors.white)),
        backgroundColor: const Color(0xFF10B981),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ));
    } catch (e) {
      messenger.showSnackBar(SnackBar(
        content: Text('Error: ${e.toString().replaceAll('Exception: ', '')}',
            style: GoogleFonts.inter(color: Colors.white)),
        backgroundColor: const Color(0xFFEF4444),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ));
    }
  }

  Future<bool> _showDeleteDialog(UserModel user) async {
    return await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: Row(children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                    color: const Color(0xFFEF4444).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10)),
                child: const Icon(Icons.delete_outline_rounded,
                    color: Color(0xFFEF4444), size: 22),
              ),
              const SizedBox(width: 12),
              Text('Delete User', style: GoogleFonts.outfit(fontWeight: FontWeight.w700)),
            ]),
            content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Are you sure you want to permanently delete:',
                  style: GoogleFonts.inter(fontSize: 14, color: const Color(0xFF6B7280))),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFFF9FAFB),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE5E7EB)),
                ),
                child: Row(children: [
                  _avatarWidget(user.name, 36),
                  const SizedBox(width: 10),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(user.name, style: GoogleFonts.outfit(fontWeight: FontWeight.w700, fontSize: 14)),
                    Text(user.email, style: GoogleFonts.inter(fontSize: 12, color: const Color(0xFF6B7280))),
                  ])),
                ]),
              ),
              const SizedBox(height: 10),
              Text('This action cannot be undone.',
                  style: GoogleFonts.inter(fontSize: 12, color: const Color(0xFFEF4444))),
            ]),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text('Cancel', style: GoogleFonts.inter(color: const Color(0xFF6B7280), fontWeight: FontWeight.w600)),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFEF4444),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  elevation: 0,
                ),
                onPressed: () => Navigator.pop(ctx, true),
                child: Text('Delete', style: GoogleFonts.inter(fontWeight: FontWeight.w700)),
              ),
            ],
          ),
        ) ??
        false;
  }

  Future<void> _handleLogout() async {
    await context.read<AuthProvider>().logout();
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, '/login', (_) => false);
  }

  // ─── Build ────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // Back button → logout + go to login (clear stack)
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (!didPop) {
          await _handleLogout();
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF3F4F6),
        appBar: _buildAppBar(),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator(color: Color(0xFF6366F1)))
            : RefreshIndicator(
                color: const Color(0xFF6366F1),
                onRefresh: _loadData,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildWelcomeBanner(),
                      const SizedBox(height: 20),
                      _buildStatCards(),
                      const SizedBox(height: 28),
                      _buildSectionHeader(
                          'User Management', Icons.manage_accounts_rounded,
                          subtitle: '${_users.length} registered users'),
                      const SizedBox(height: 12),
                      _buildUserList(),
                      const SizedBox(height: 28),
                      _buildSectionHeader(
                          'Emotion Monitoring', Icons.sentiment_satisfied_alt_rounded,
                          subtitle: '$_totalLogs total logs'),
                      const SizedBox(height: 12),
                      _buildEmotionList(),
                    ],
                  ),
                ),
              ),
      ),
    );
  }

  // ─── AppBar ───────────────────────────────────────────────────────────────

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      automaticallyImplyLeading: false,
      title: Row(children: [
        Container(
          width: 36, height: 36,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
              begin: Alignment.topLeft, end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Center(child: Icon(Icons.shield_rounded, color: Colors.white, size: 20)),
        ),
        const SizedBox(width: 10),
        Text('Admin Dashboard',
            style: GoogleFonts.outfit(
                fontSize: 18, fontWeight: FontWeight.w800, color: const Color(0xFF111827))),
      ]),
      actions: [
        IconButton(
          onPressed: _handleLogout,
          icon: const Icon(Icons.logout_rounded, color: Color(0xFF6B7280)),
          tooltip: 'Logout',
        ),
        const SizedBox(width: 4),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(height: 1, color: const Color(0xFFE5E7EB)),
      ),
    );
  }

  // ─── Welcome Banner ───────────────────────────────────────────────────────

  Widget _buildWelcomeBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6366F1).withValues(alpha: 0.3),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('System Overview', style: GoogleFonts.outfit(
              fontSize: 20, fontWeight: FontWeight.w800, color: Colors.white)),
          const SizedBox(height: 4),
          Text('Monitor users and emotion analytics',
              style: GoogleFonts.inter(fontSize: 13, color: Colors.white.withValues(alpha: 0.8))),
        ])),
        const Icon(Icons.analytics_rounded, color: Colors.white, size: 42),
      ]),
    );
  }

  // ─── Stat Cards ───────────────────────────────────────────────────────────

  Widget _buildStatCards() {
    final cards = [
      ..._roleConfig.map((rc) => _StatItem(
            icon: rc.icon,
            label: rc.label,
            count: _roleCounts[rc.role] ?? 0,
            color: rc.color,
          )),
      _StatItem(
        icon: Icons.bar_chart_rounded,
        label: 'Emotion Logs',
        count: _totalLogs,
        color: const Color(0xFFEF4444),
      ),
    ];

    return GridView.count(
      crossAxisCount: 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 1.65,
      children: cards.map((item) => _buildStatCard(item)).toList(),
    );
  }

  Widget _buildStatCard(_StatItem item) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 2)),
        ],
      ),
      child: Row(children: [
        Container(
          width: 44, height: 44,
          decoration: BoxDecoration(
            color: item.color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(item.icon, color: item.color, size: 22),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(item.count.toString(),
                style: GoogleFonts.outfit(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF111827),
                    height: 1)),
            const SizedBox(height: 2),
            Text(item.label,
                style: GoogleFonts.inter(
                    fontSize: 12,
                    color: const Color(0xFF6B7280),
                    fontWeight: FontWeight.w500),
                overflow: TextOverflow.ellipsis),
          ],
        )),
      ]),
    );
  }

  // ─── Section Header ───────────────────────────────────────────────────────

  Widget _buildSectionHeader(String title, IconData icon, {String? subtitle}) {
    return Row(children: [
      Container(
        width: 36, height: 36,
        decoration: BoxDecoration(
          color: const Color(0xFF6366F1).withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: const Color(0xFF6366F1), size: 18),
      ),
      const SizedBox(width: 10),
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title,
            style: GoogleFonts.outfit(
                fontSize: 16, fontWeight: FontWeight.w800, color: const Color(0xFF111827))),
        if (subtitle != null)
          Text(subtitle,
              style: GoogleFonts.inter(fontSize: 11, color: const Color(0xFF9CA3AF))),
      ]),
    ]);
  }

  // ─── User List ────────────────────────────────────────────────────────────

  Widget _buildUserList() {
    if (_users.isEmpty) {
      return _emptyState(
          Icons.people_outline_rounded, 'No registered users yet');
    }
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        children: List.generate(_users.length, (i) {
          final user = _users[i];
          final isLast = i == _users.length - 1;
          return _buildUserTile(user, isLast);
        }),
      ),
    );
  }

  Widget _buildUserTile(UserModel user, bool isLast) {
    final roleColor = _roleColorFor(user.role);
    final formattedDate = _formatDate(user.createdAt);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : const Border(bottom: BorderSide(color: Color(0xFFF3F4F6), width: 1)),
      ),
      child: Row(children: [
        _avatarWidget(user.name, 40),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(user.name,
                style: GoogleFonts.outfit(
                    fontSize: 14, fontWeight: FontWeight.w700, color: const Color(0xFF111827)),
                overflow: TextOverflow.ellipsis),
            const SizedBox(height: 2),
            Text(user.email,
                style: GoogleFonts.inter(fontSize: 12, color: const Color(0xFF6B7280)),
                overflow: TextOverflow.ellipsis),
            const SizedBox(height: 5),
            Row(children: [
              _roleBadge(user.roleDisplayName, roleColor),
              const SizedBox(width: 6),
              Text(formattedDate,
                  style: GoogleFonts.inter(fontSize: 10, color: const Color(0xFF9CA3AF))),
            ]),
          ]),
        ),
        const SizedBox(width: 8),
        // Delete button — only for non-admin users
        if (user.role != 'admin')
          IconButton(
            onPressed: () => _deleteUser(user),
            icon: const Icon(Icons.delete_outline_rounded, color: Color(0xFFEF4444), size: 20),
            tooltip: 'Delete user',
            style: IconButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444).withValues(alpha: 0.08),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
          ),
      ]),
    );
  }

  Widget _roleBadge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(label,
          style: GoogleFonts.inter(
              fontSize: 10, fontWeight: FontWeight.w700, color: color)),
    );
  }

  // ─── Emotion List ─────────────────────────────────────────────────────────

  Widget _buildEmotionList() {
    if (_emotionLogs.isEmpty) {
      return _emptyState(
        Icons.sentiment_satisfied_outlined,
        'No emotion logs recorded yet',
        subtitle: 'Logs appear after children use the emotion detection feature',
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        children: List.generate(_emotionLogs.length, (i) {
          final log = _emotionLogs[i];
          final isLast = i == _emotionLogs.length - 1;
          return _buildEmotionTile(log, isLast);
        }),
      ),
    );
  }

  Widget _buildEmotionTile(EmotionLog log, bool isLast) {
    final emotionColor = _emotionColorFor(log.emotion);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : const Border(bottom: BorderSide(color: Color(0xFFF3F4F6), width: 1)),
      ),
      child: Row(children: [
        Container(
          width: 40, height: 40,
          decoration: BoxDecoration(
            color: emotionColor.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: Text(_emotionEmoji(log.emotion),
                style: const TextStyle(fontSize: 20)),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(log.childName,
              style: GoogleFonts.outfit(
                  fontSize: 13, fontWeight: FontWeight.w700, color: const Color(0xFF111827))),
          const SizedBox(height: 2),
          Row(children: [
            _roleBadge(log.emotion.toUpperCase(), emotionColor),
            const SizedBox(width: 6),
            Text(log.confidencePercent,
                style: GoogleFonts.inter(
                    fontSize: 11, color: const Color(0xFF6B7280), fontWeight: FontWeight.w600)),
          ]),
        ])),
        Text(_formatDate(log.timestamp),
            style: GoogleFonts.inter(fontSize: 10, color: const Color(0xFF9CA3AF))),
      ]),
    );
  }

  // ─── Helpers ──────────────────────────────────────────────────────────────

  Widget _emptyState(IconData icon, String message, {String? subtitle}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8)],
      ),
      child: Column(children: [
        Icon(icon, size: 48, color: const Color(0xFFD1D5DB)),
        const SizedBox(height: 12),
        Text(message, textAlign: TextAlign.center,
            style: GoogleFonts.outfit(
                fontSize: 15, fontWeight: FontWeight.w700, color: const Color(0xFF6B7280))),
        if (subtitle != null) ...[
          const SizedBox(height: 6),
          Text(subtitle, textAlign: TextAlign.center,
              style: GoogleFonts.inter(fontSize: 12, color: const Color(0xFF9CA3AF))),
        ],
      ]),
    );
  }

  Widget _avatarWidget(String name, double size) {
    final initials = name.isNotEmpty
        ? name.trim().split(' ').map((w) => w.isNotEmpty ? w[0] : '').take(2).join().toUpperCase()
        : '?';
    final colorIndex = name.isEmpty ? 0 : name.codeUnitAt(0) % _avatarColors.length;
    return Container(
      width: size, height: size,
      decoration: BoxDecoration(
        color: _avatarColors[colorIndex].withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(size * 0.3),
      ),
      child: Center(child: Text(initials,
          style: GoogleFonts.outfit(
              fontSize: size * 0.36,
              fontWeight: FontWeight.w800,
              color: _avatarColors[colorIndex]))),
    );
  }

  static const _avatarColors = [
    Color(0xFF6366F1), Color(0xFF10B981), Color(0xFFF59E0B),
    Color(0xFFEF4444), Color(0xFF8B5CF6), Color(0xFF3B82F6),
  ];

  Color _roleColorFor(String role) {
    switch (role) {
      case 'child':     return const Color(0xFF3B82F6);
      case 'parent':    return const Color(0xFF10B981);
      case 'teacher':   return const Color(0xFFF59E0B);
      case 'therapist': return const Color(0xFF8B5CF6);
      default:          return const Color(0xFF6B7280);
    }
  }

  Color _emotionColorFor(String emotion) {
    switch (emotion.toLowerCase()) {
      case 'happy':    return const Color(0xFF10B981);
      case 'sad':      return const Color(0xFF3B82F6);
      case 'angry':    return const Color(0xFFEF4444);
      case 'neutral':  return const Color(0xFF6B7280);
      case 'surprised':return const Color(0xFFF59E0B);
      case 'fearful':  return const Color(0xFF8B5CF6);
      case 'disgusted':return const Color(0xFFD97706);
      default:         return const Color(0xFF6B7280);
    }
  }

  String _emotionEmoji(String emotion) {
    switch (emotion.toLowerCase()) {
      case 'happy':    return '😊';
      case 'sad':      return '😢';
      case 'angry':    return '😠';
      case 'neutral':  return '😐';
      case 'surprised':return '😲';
      case 'fearful':  return '😨';
      case 'disgusted':return '😒';
      default:         return '🙂';
    }
  }

  String _formatDate(DateTime dt) {
    final months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    return '${months[dt.month - 1]} ${dt.day}, ${dt.year}';
  }
}

// ─── Supporting data classes ────────────────────────────────────────────────

class _RoleCard {
  final String role, label;
  final IconData icon;
  final Color color;
  const _RoleCard(this.role, this.label, this.icon, this.color);
}

class _StatItem {
  final IconData icon;
  final String label;
  final int count;
  final Color color;
  const _StatItem({required this.icon, required this.label, required this.count, required this.color});
}
