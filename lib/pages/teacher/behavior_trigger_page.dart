import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:animate_do/animate_do.dart';
import 'package:provider/provider.dart';
import '../../localization/app_localizations.dart';
import '../../providers/language_provider.dart';
import '../../database/database_helper.dart';

/// ⚠️ Behavior Trigger Logs — teachers log and view behavior triggers
class BehaviorTriggerPage extends StatefulWidget {
  final int teacherId;
  const BehaviorTriggerPage({super.key, required this.teacherId});

  @override
  State<BehaviorTriggerPage> createState() => _BehaviorTriggerPageState();
}

class _BehaviorTriggerPageState extends State<BehaviorTriggerPage> {
  final _db = DatabaseHelper.instance;
  List<Map<String, dynamic>> _triggers = [];
  List<Map<String, dynamic>> _students = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final triggers = await _db.getTriggersByTeacher(widget.teacherId);
    final students = await _db.getStudentsByTeacher(widget.teacherId);
    if (mounted) setState(() { _triggers = triggers; _students = students; _loading = false; });
  }

  List<String> _triggerTypes(BuildContext context) => [
    translate('trigger_loud_noise'),
    translate('trigger_crowded'),
    translate('trigger_sudden_instruction'),
    translate('trigger_routine_change'),
    translate('trigger_other'),
  ];

  @override
  Widget build(BuildContext context) {
    context.watch<LanguageProvider>();
    return Scaffold(
      backgroundColor: const Color(0xFFF1F8F5),
      appBar: AppBar(
        title: Text(translate('behavior_trigger_logs'),
            style: GoogleFonts.outfit(fontWeight: FontWeight.w700)),
        backgroundColor: Colors.orange.shade700,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showLogDialog(context),
        backgroundColor: Colors.orange.shade700,
        label: Text(translate('log_trigger')),
        icon: const Icon(Icons.add),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _triggers.isEmpty
              ? _emptyState()
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
                    itemCount: _triggers.length,
                    itemBuilder: (_, i) => FadeInLeft(
                      delay: Duration(milliseconds: i * 50),
                      child: _buildTriggerCard(_triggers[i]),
                    ),
                  ),
                ),
    );
  }

  Widget _buildTriggerCard(Map<String, dynamic> t) {
    final type = t['trigger_type'] as String? ?? '—';
    final reaction = t['reaction'] as String? ?? '—';
    final duration = t['duration_min'] as int? ?? 0;
    final notes = t['notes'] as String? ?? '';
    final studentName = t['student_name'] as String? ?? '—';
    final ts = t['timestamp'] as String? ?? '—';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.orange.withValues(alpha: 0.3)),
        boxShadow: [BoxShadow(color: Colors.orange.withValues(alpha: 0.06), blurRadius: 10)],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Text('⚠️', style: TextStyle(fontSize: 22)),
          const SizedBox(width: 8),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(type, style: GoogleFonts.outfit(fontSize: 15, fontWeight: FontWeight.w700)),
            Text(studentName, style: GoogleFonts.inter(fontSize: 12, color: Colors.grey.shade600)),
          ])),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 20),
            onPressed: () async {
              await _db.deleteBehaviorTrigger(t['id'] as int);
              _load();
            },
          ),
        ]),
        const SizedBox(height: 8),
        _detail('Reaction', reaction),
        _detail('Duration', '$duration min'),
        if (notes.isNotEmpty) _detail('Notes', notes),
        _detail('Time', ts.length > 16 ? ts.substring(0, 16) : ts),
      ]),
    );
  }

  Widget _detail(String label, String value) => Padding(
    padding: const EdgeInsets.only(bottom: 3),
    child: Row(children: [
      Text('$label: ', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.grey)),
      Expanded(child: Text(value, style: const TextStyle(fontSize: 12))),
    ]),
  );

  Widget _emptyState() => Center(
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      const Text('⚠️', style: TextStyle(fontSize: 56)),
      const SizedBox(height: 12),
      Text(translate('no_triggers_yet'), style: GoogleFonts.outfit(fontSize: 16, color: Colors.grey)),
      const SizedBox(height: 80),
    ]),
  );

  void _showLogDialog(BuildContext context) {
    final reactionCtrl = TextEditingController();
    final durationCtrl = TextEditingController();
    final notesCtrl = TextEditingController();
    String? selectedTrigger;
    Map<String, dynamic>? selectedStudent;
    final types = _triggerTypes(context);

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(translate('add_trigger'),
              style: GoogleFonts.outfit(fontWeight: FontWeight.w800)),
          content: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              // Student picker
              DropdownButtonFormField<Map<String, dynamic>>(
                decoration: _deco(translate('student_profiles')),
                items: _students.map((s) => DropdownMenuItem(
                  value: s,
                  child: Text(s['name'] as String),
                )).toList(),
                onChanged: (v) => setLocal(() => selectedStudent = v),
              ),
              const SizedBox(height: 10),
              // Trigger type picker
              DropdownButtonFormField<String>(
                decoration: _deco(translate('trigger_type')),
                items: types.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                onChanged: (v) => setLocal(() => selectedTrigger = v),
              ),
              const SizedBox(height: 10),
              TextField(controller: reactionCtrl,
                  decoration: _deco(translate('child_reaction'))),
              const SizedBox(height: 10),
              TextField(controller: durationCtrl,
                  keyboardType: TextInputType.number,
                  decoration: _deco(translate('duration_minutes'))),
              const SizedBox(height: 10),
              TextField(controller: notesCtrl,
                  maxLines: 3,
                  decoration: _deco(translate('trigger_notes'))),
            ]),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(translate('cancel'))),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange.shade700,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
              onPressed: () async {
                if (selectedTrigger == null || selectedStudent == null) return;
                await _db.insertBehaviorTrigger({
                  'teacher_id': widget.teacherId,
                  'student_id': selectedStudent!['id'],
                  'student_name': selectedStudent!['name'],
                  'trigger_type': selectedTrigger,
                  'reaction': reactionCtrl.text.trim(),
                  'duration_min': int.tryParse(durationCtrl.text) ?? 0,
                  'notes': notesCtrl.text.trim(),
                  'timestamp': DateTime.now().toIso8601String(),
                });
                if (ctx.mounted) Navigator.pop(ctx);
                _load();
              },
              child: Text(translate('save'), style: const TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _deco(String hint) => InputDecoration(
    hintText: hint,
    filled: true,
    fillColor: const Color(0xFFF5F5F5),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
  );
}
