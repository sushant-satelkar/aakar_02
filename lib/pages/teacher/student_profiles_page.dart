import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:animate_do/animate_do.dart';
import 'package:provider/provider.dart';
import '../../localization/app_localizations.dart';
import '../../providers/language_provider.dart';
import '../../providers/auth_provider.dart';
import '../../database/database_helper.dart';

/// 👨‍🎓 Student Profiles — real students assigned to this teacher
class StudentProfilesPage extends StatefulWidget {
  final int teacherId;
  const StudentProfilesPage({super.key, required this.teacherId});

  @override
  State<StudentProfilesPage> createState() => _StudentProfilesPageState();
}

class _StudentProfilesPageState extends State<StudentProfilesPage> {
  final _db = DatabaseHelper.instance;
  List<Map<String, dynamic>> _students = [];
  List<Map<String, dynamic>> _allChildren = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadStudents();
  }

  Future<void> _loadStudents() async {
    setState(() => _loading = true);
    final students = await _db.getStudentsByTeacher(widget.teacherId);
    final allChildren = await _db.getUsersByRole('child');
    if (mounted) {
      setState(() {
        _students = students;
        _allChildren = allChildren;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    context.watch<LanguageProvider>();
    return Scaffold(
      backgroundColor: const Color(0xFFF1F8F5),
      appBar: AppBar(
        title: Text(translate('student_profiles'),
            style: GoogleFonts.outfit(fontWeight: FontWeight.w700)),
        backgroundColor: const Color(0xFF00897B),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.person_add_rounded),
            tooltip: translate('assign_students'),
            onPressed: _showAssignDialog,
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF00897B)))
          : _students.isEmpty
              ? _buildEmptyState()
              : RefreshIndicator(
                  onRefresh: _loadStudents,
                  color: const Color(0xFF00897B),
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _students.length,
                    itemBuilder: (ctx, i) {
                      return FadeInLeft(
                        delay: Duration(milliseconds: i * 60),
                        child: _buildStudentCard(_students[i]),
                      );
                    },
                  ),
                ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('📚', style: TextStyle(fontSize: 64)),
            const SizedBox(height: 16),
            Text(translate('no_students_assigned'),
                style: GoogleFonts.outfit(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF1A1A2E))),
            const SizedBox(height: 12),
            Text(translate('no_students_subtitle'),
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(fontSize: 14, color: Colors.grey.shade600)),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _showAssignDialog,
              icon: const Icon(Icons.person_add),
              label: Text(translate('assign_students')),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00897B),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStudentCard(Map<String, dynamic> student) {
    final name = student['name'] as String? ?? '—';
    final email = student['email'] as String? ?? '—';
    final createdAt = student['created_at'] as String? ?? '—';
    final initial = name.isNotEmpty ? name[0].toUpperCase() : '?';
    const color = Color(0xFF00897B);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 12,
              offset: const Offset(0, 4))
        ],
      ),
      child: Row(children: [
        CircleAvatar(
          radius: 28,
          backgroundColor: color.withValues(alpha: 0.15),
          child: Text(initial,
              style: GoogleFonts.outfit(
                  fontSize: 22, fontWeight: FontWeight.w800, color: color)),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(name,
                style: GoogleFonts.outfit(
                    fontSize: 16, fontWeight: FontWeight.w700)),
            const SizedBox(height: 3),
            Text(email,
                style: GoogleFonts.inter(fontSize: 12, color: Colors.grey.shade600)),
            const SizedBox(height: 3),
            Row(children: [
              const Icon(Icons.calendar_today_rounded, size: 12, color: Colors.grey),
              const SizedBox(width: 4),
              Text('${translate('last_activity')}: ${createdAt.length > 10 ? createdAt.substring(0, 10) : createdAt}',
                  style: const TextStyle(fontSize: 11, color: Colors.grey)),
            ]),
          ]),
        ),
        IconButton(
          icon: const Icon(Icons.person_remove_rounded, color: Colors.redAccent),
          tooltip: translate('delete'),
          onPressed: () async {
            await _db.removeStudentFromTeacher(widget.teacherId, student['id'] as int);
            _loadStudents();
          },
        ),
      ]),
    );
  }

  void _showAssignDialog() {
    final teacherStudentIds = _students.map((s) => s['id'] as int).toSet();
    final unassigned = _allChildren
        .where((c) => !teacherStudentIds.contains(c['id'] as int))
        .toList();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(translate('assign_students'),
            style: GoogleFonts.outfit(fontWeight: FontWeight.w800)),
        content: unassigned.isEmpty
            ? Padding(
                padding: const EdgeInsets.all(8),
                child: Text(translate('no_students_assigned'),
                    style: GoogleFonts.inter(color: Colors.grey)),
              )
            : SizedBox(
                width: double.maxFinite,
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: unassigned.length,
                  itemBuilder: (_, i) {
                    final s = unassigned[i];
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: const Color(0xFF00897B).withValues(alpha: 0.15),
                        child: Text((s['name'] as String)[0].toUpperCase(),
                            style: const TextStyle(
                                color: Color(0xFF00897B), fontWeight: FontWeight.bold)),
                      ),
                      title: Text(s['name'] as String),
                      subtitle: Text(s['email'] as String),
                      onTap: () async {
                        await _db.assignStudentToTeacher(
                            widget.teacherId, s['id'] as int);
                        if (ctx.mounted) Navigator.pop(ctx);
                        _loadStudents();
                      },
                    );
                  },
                ),
              ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(translate('cancel'))),
        ],
      ),
    );
  }
}
