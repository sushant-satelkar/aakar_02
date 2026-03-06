import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:animate_do/animate_do.dart';
import '../../providers/auth_provider.dart';
import '../../providers/language_provider.dart';
import '../../localization/app_localizations.dart';
import '../../database/database_helper.dart';
import '../teacher/student_profiles_page.dart';
import '../teacher/emotion_progress_page.dart';
import '../teacher/classroom_session_page.dart';
import '../teacher/behavior_trigger_page.dart';
import '../teacher/session_notes_page.dart';
import '../teacher/parent_communication_page.dart';
import '../teacher/therapy_coordination_page.dart';
import '../teacher/activity_library_page.dart';
import '../teacher/report_generator_page.dart';
import '../teacher/ai_recommendations_page.dart';

/// 👩‍🏫 Teacher Dashboard — full-featured classroom support hub
class TeacherDashboard extends StatefulWidget {
  const TeacherDashboard({super.key});

  @override
  State<TeacherDashboard> createState() => _TeacherDashboardState();
}

class _TeacherDashboardState extends State<TeacherDashboard> {
  final _db = DatabaseHelper.instance;
  int _currentTab = 0;
  int _studentCount = 0;
  int _triggerCount = 0;
  int _notesCount = 0;
  bool _loading = true;

  static const _green = Color(0xFF2E7D32);
  static const _teal = Color(0xFF00897B);

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    setState(() => _loading = true);
    final auth = context.read<AuthProvider>();
    final teacherId = auth.currentUser?.id ?? 0;
    final students = await _db.getStudentsByTeacher(teacherId);
    final triggers = await _db.getTriggersByTeacher(teacherId);
    final notes = await _db.getNotesByTeacher(teacherId);
    if (mounted) {
      setState(() {
        _studentCount = students.length;
        _triggerCount = triggers.length;
        _notesCount = notes.length;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    // Watch language so rebuild happens on language switch
    context.watch<LanguageProvider>();
    final userName = auth.currentUser?.fullName ?? translate('teacher_name');
    final teacherId = auth.currentUser?.id ?? 0;

    final tabs = [
      _HomeTab(
        teacherName: userName,
        studentCount: _studentCount,
        triggerCount: _triggerCount,
        notesCount: _notesCount,
        loading: _loading,
        teacherId: teacherId,
        onRefresh: _loadStats,
      ),
      StudentProfilesPage(teacherId: teacherId),
      EmotionProgressPage(teacherId: teacherId),
      ClassroomSessionPage(teacherId: teacherId),
      _MoreTab(teacherId: teacherId),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF1F8F5),
      body: tabs[_currentTab],
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildBottomNav() {
    final items = [
      (Icons.dashboard_rounded, translate('home')),
      (Icons.people_rounded, translate('student_profiles')),
      (Icons.bar_chart_rounded, translate('emotion_learning_progress')),
      (Icons.monitor_rounded, translate('classroom_session_monitor')),
      (Icons.apps_rounded, 'More'),
    ];
    return NavigationBar(
      selectedIndex: _currentTab,
      onDestinationSelected: (i) => setState(() => _currentTab = i),
      backgroundColor: Colors.white,
      indicatorColor: _teal.withValues(alpha: 0.15),
      destinations: items
          .map((item) => NavigationDestination(
                icon: Icon(item.$1),
                label: item.$2,
                selectedIcon: Icon(item.$1, color: _teal),
              ))
          .toList(),
      labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
    );
  }
}

// ── Home Tab ─────────────────────────────────────────────────────────────────

class _HomeTab extends StatelessWidget {
  final String teacherName;
  final int studentCount, triggerCount, notesCount, teacherId;
  final bool loading;
  final VoidCallback onRefresh;

  const _HomeTab({
    required this.teacherName,
    required this.studentCount,
    required this.triggerCount,
    required this.notesCount,
    required this.loading,
    required this.teacherId,
    required this.onRefresh,
  });

  static const _green = Color(0xFF2E7D32);
  static const _teal = Color(0xFF00897B);

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async => onRefresh(),
      color: _teal,
      child: CustomScrollView(
        slivers: [
          _buildAppBar(context),
          SliverPadding(
            padding: const EdgeInsets.all(20),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _buildStatsRow(),
                const SizedBox(height: 24),
                FadeInDown(
                  delay: const Duration(milliseconds: 100),
                  child: Text(translate('quick_actions'),
                      style: GoogleFonts.outfit(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF1A1A2E))),
                ),
                const SizedBox(height: 12),
                _buildFeatureGrid(context),
                const SizedBox(height: 24),
                _buildStrategyCard(),
                const SizedBox(height: 80),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  SliverAppBar _buildAppBar(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 170,
      pinned: true,
      backgroundColor: _green,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [_teal, _green],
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
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Center(child: Text('👩‍🏫', style: TextStyle(fontSize: 24))),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(teacherName,
                              style: GoogleFonts.outfit(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white)),
                          Text(translate('teacher_dashboard'),
                              style: GoogleFonts.inter(
                                  fontSize: 13, color: Colors.white70)),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.settings_outlined, color: Colors.white),
                      onPressed: () => Navigator.pushNamed(context, '/settings'),
                    ),
                    IconButton(
                      icon: const Icon(Icons.logout, color: Colors.white),
                      onPressed: () {
                        context.read<AuthProvider>().logout();
                        Navigator.pushReplacementNamed(context, '/login');
                      },
                    ),
                  ]),
                  const SizedBox(height: 16),
                  Text(translate('classroom_support'),
                      style: GoogleFonts.inter(
                          fontSize: 14,
                          color: Colors.white70,
                          fontStyle: FontStyle.italic)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatsRow() {
    return FadeInDown(
      child: Row(children: [
        _miniStat('$studentCount', translate('student_profiles'), Icons.people, _teal),
        const SizedBox(width: 10),
        _miniStat('$triggerCount', translate('behavior_trigger_logs'), Icons.warning_amber, Colors.orange),
        const SizedBox(width: 10),
        _miniStat('$notesCount', translate('session_notes'), Icons.note_alt, Colors.blue),
      ]),
    );
  }

  Widget _miniStat(String val, String label, IconData icon, Color color) =>
      Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                  color: color.withValues(alpha: 0.15),
                  blurRadius: 10,
                  offset: const Offset(0, 4))
            ],
          ),
          child: Column(children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 4),
            Text(val,
                style: GoogleFonts.outfit(
                    fontSize: 22, fontWeight: FontWeight.w800, color: color)),
            Text(label,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 9, color: Colors.grey),
                maxLines: 2),
          ]),
        ),
      );

  Widget _buildFeatureGrid(BuildContext context) {
    final features = [
      _Feat('👨‍🎓', translate('student_profiles'), Colors.teal,
          () => _nav(context, StudentProfilesPage(teacherId: teacherId))),
      _Feat('📊', translate('emotion_learning_progress'), Colors.blue,
          () => _nav(context, EmotionProgressPage(teacherId: teacherId))),
      _Feat('🖥️', translate('classroom_session_monitor'), Colors.purple,
          () => _nav(context, ClassroomSessionPage(teacherId: teacherId))),
      _Feat('💡', translate('ai_exercise_recommendations'), const Color(0xFF43A047),
          () => _nav(context, AiRecommendationsPage(teacherId: teacherId))),
      _Feat('⚠️', translate('behavior_trigger_logs'), Colors.orange,
          () => _nav(context, BehaviorTriggerPage(teacherId: teacherId))),
      _Feat('📝', translate('session_notes'), Colors.indigo,
          () => _nav(context, SessionNotesPage(teacherId: teacherId))),
      _Feat('💬', translate('parent_communication'), const Color(0xFFE91E63),
          () => _nav(context, ParentCommunicationPage(teacherId: teacherId))),
      _Feat('🩺', translate('therapy_coordination'), Colors.cyan,
          () => _nav(context, TherapyCoordinationPage(teacherId: teacherId))),
      _Feat('🎮', translate('activity_library'), Colors.deepOrange,
          () => _nav(context, ActivityLibraryPage())),
      _Feat('📋', translate('report_generator'), const Color(0xFF5C6BC0),
          () => _nav(context, ReportGeneratorPage(teacherId: teacherId))),
    ];

    return GridView.count(
      crossAxisCount: 4,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 10,
      mainAxisSpacing: 10,
      children: features.asMap().entries.map((e) {
        final f = e.value;
        return FadeInDown(
          delay: Duration(milliseconds: 120 + e.key * 40),
          child: GestureDetector(
            onTap: f.onTap,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                      color: f.color.withValues(alpha: 0.18),
                      blurRadius: 10,
                      offset: const Offset(0, 4))
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: f.color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Center(child: Text(f.emoji, style: const TextStyle(fontSize: 18))),
                  ),
                  const SizedBox(height: 5),
                  Text(f.label,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      style: GoogleFonts.inter(
                          fontSize: 9,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF333366),
                          height: 1.2)),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildStrategyCard() {
    final strategies = [
      ('📋', 'Visual schedules reduce anxiety'),
      ('🔇', 'Quiet zones for overwhelm'),
      ('⏰', 'Advance warning for transitions'),
      ('👏', 'Positive reinforcement'),
      ('🎯', 'Clear, simple instructions'),
      ('🎨', 'Sensory breaks throughout the day'),
    ];
    return FadeInUp(
      delay: const Duration(milliseconds: 400),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 4))
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('🏫 Classroom Strategies',
                style: GoogleFonts.outfit(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF1A1A2E))),
            const SizedBox(height: 12),
            ...strategies.map((s) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(children: [
                    Text(s.$1, style: const TextStyle(fontSize: 20)),
                    const SizedBox(width: 10),
                    Expanded(child: Text(s.$2, style: const TextStyle(fontSize: 13))),
                  ]),
                )),
          ],
        ),
      ),
    );
  }

  void _nav(BuildContext context, Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }
}

// ── More Tab ─────────────────────────────────────────────────────────────────

class _MoreTab extends StatelessWidget {
  final int teacherId;
  const _MoreTab({required this.teacherId});

  @override
  Widget build(BuildContext context) {
    context.watch<LanguageProvider>();
    final items = [
      _MoreItem(Icons.warning_amber_rounded, translate('behavior_trigger_logs'),
          Colors.orange, BehaviorTriggerPage(teacherId: teacherId)),
      _MoreItem(Icons.note_alt_rounded, translate('session_notes'),
          Colors.indigo, SessionNotesPage(teacherId: teacherId)),
      _MoreItem(Icons.message_rounded, translate('parent_communication'),
          const Color(0xFFE91E63), ParentCommunicationPage(teacherId: teacherId)),
      _MoreItem(Icons.health_and_safety_rounded, translate('therapy_coordination'),
          Colors.cyan, TherapyCoordinationPage(teacherId: teacherId)),
      _MoreItem(Icons.library_books_rounded, translate('activity_library'),
          Colors.deepOrange, ActivityLibraryPage()),
      _MoreItem(Icons.picture_as_pdf_rounded, translate('report_generator'),
          const Color(0xFF5C6BC0), ReportGeneratorPage(teacherId: teacherId)),
      _MoreItem(Icons.lightbulb_rounded, translate('ai_exercise_recommendations'),
          const Color(0xFF43A047), AiRecommendationsPage(teacherId: teacherId)),
    ];
    return Scaffold(
      backgroundColor: const Color(0xFFF1F8F5),
      appBar: AppBar(
        title: Text('More', style: GoogleFonts.outfit(fontWeight: FontWeight.w700)),
        backgroundColor: const Color(0xFF00897B),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, i) {
          final item = items[i];
          return FadeInLeft(
            delay: Duration(milliseconds: i * 60),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: item.color.withValues(alpha: 0.15),
                child: Icon(item.icon, color: item.color),
              ),
              title: Text(item.label,
                  style: GoogleFonts.poppins(
                      fontSize: 14, fontWeight: FontWeight.w600)),
              trailing: const Icon(Icons.chevron_right_rounded, color: Colors.grey),
              tileColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              onTap: () =>
                  Navigator.push(context, MaterialPageRoute(builder: (_) => item.page)),
            ),
          );
        },
      ),
    );
  }
}

class _MoreItem {
  final IconData icon;
  final String label;
  final Color color;
  final Widget page;
  const _MoreItem(this.icon, this.label, this.color, this.page);
}

class _Feat {
  final String emoji, label;
  final Color color;
  final VoidCallback onTap;
  const _Feat(this.emoji, this.label, this.color, this.onTap);
}
