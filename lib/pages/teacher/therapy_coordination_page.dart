import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:animate_do/animate_do.dart';
import 'package:provider/provider.dart';
import '../../localization/app_localizations.dart';
import '../../providers/language_provider.dart';
import '../../database/database_helper.dart';

/// 🩺 Therapy Coordination — view-only therapy info for teacher
class TherapyCoordinationPage extends StatefulWidget {
  final int teacherId;
  const TherapyCoordinationPage({super.key, required this.teacherId});

  @override
  State<TherapyCoordinationPage> createState() => _TherapyCoordinationPageState();
}

class _TherapyCoordinationPageState extends State<TherapyCoordinationPage> {
  final _db = DatabaseHelper.instance;
  List<Map<String, dynamic>> _children = [];
  Map<int, List<Map<String, dynamic>>> _sessions = {};
  Map<int, List<Map<String, dynamic>>> _goals = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    // Use therapy_children (the therapist's patient list) as the coordination source
    final children = await _db.getAllTherapyChildren();
    final Map<int, List<Map<String, dynamic>>> sessions = {};
    final Map<int, List<Map<String, dynamic>>> goals = {};
    for (final c in children) {
      final id = c['id'] as int;
      sessions[id] = (await _db.getSessionsByChild(id)).take(3).toList();
      goals[id] = await _db.getGoalsByChild(id);
    }
    if (mounted) setState(() { _children = children; _sessions = sessions; _goals = goals; _loading = false; });
  }

  @override
  Widget build(BuildContext context) {
    context.watch<LanguageProvider>();
    return Scaffold(
      backgroundColor: const Color(0xFFF1F8F5),
      appBar: AppBar(
        title: Text(translate('therapy_coordination'), style: GoogleFonts.outfit(fontWeight: FontWeight.w700)),
        backgroundColor: Colors.cyan.shade800,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _children.isEmpty
              ? _emptyState()
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _children.length,
                    itemBuilder: (_, i) => FadeInLeft(
                      delay: Duration(milliseconds: i * 60),
                      child: _buildChildCard(_children[i]),
                    ),
                  ),
                ),
    );
  }

  Widget _buildChildCard(Map<String, dynamic> child) {
    final id = child['id'] as int;
    final name = child['name'] as String? ?? '—';
    final progress = child['progress'] as String? ?? '—';
    final kidSessions = _sessions[id] ?? [];
    final kidGoals = _goals[id] ?? [];

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [BoxShadow(color: Colors.cyan.withValues(alpha: 0.08), blurRadius: 12)],
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          leading: CircleAvatar(
            backgroundColor: Colors.cyan.withValues(alpha: 0.15),
            child: Text(name.isNotEmpty ? name[0] : '?',
                style: const TextStyle(color: Colors.cyan, fontWeight: FontWeight.bold)),
          ),
          title: Text(name, style: GoogleFonts.outfit(fontWeight: FontWeight.w700, fontSize: 15)),
          subtitle: Text('Progress: $progress', style: GoogleFonts.inter(fontSize: 12, color: Colors.grey.shade600)),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                _sectionLabel(translate('upcoming_sessions')),
                if (kidSessions.isEmpty)
                  Text(translate('no_sessions_info'), style: const TextStyle(fontSize: 12, color: Colors.grey))
                else
                  ...kidSessions.map((s) => _rowItem(Icons.event_rounded, '${s['activity']} — ${s['date']}')),
                const SizedBox(height: 12),
                _sectionLabel(translate('suggested_goals')),
                if (kidGoals.isEmpty)
                  Text(translate('no_goals_yet'), style: const TextStyle(fontSize: 12, color: Colors.grey))
                else
                  ...kidGoals.map((g) => _rowItem(Icons.flag_rounded, '${g['goal_name']} (${(g['current_pct'] as double).toStringAsFixed(0)}%)')),
              ]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionLabel(String txt) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(txt, style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.cyan.shade700)),
  );

  Widget _rowItem(IconData icon, String text) => Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: Row(children: [
      Icon(icon, size: 14, color: Colors.grey),
      const SizedBox(width: 6),
      Expanded(child: Text(text, style: const TextStyle(fontSize: 12))),
    ]),
  );

  Widget _emptyState() => Center(
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      const Text('🩺', style: TextStyle(fontSize: 56)),
      const SizedBox(height: 12),
      Text(translate('no_sessions_info'), style: GoogleFonts.outfit(fontSize: 16, color: Colors.grey)),
    ]),
  );
}
