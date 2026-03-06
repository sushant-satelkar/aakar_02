import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:animate_do/animate_do.dart';
import 'package:provider/provider.dart';
import '../../localization/app_localizations.dart';
import '../../providers/language_provider.dart';
import '../../database/database_helper.dart';

/// 📝 Session Notes — teachers add notes per student; visible to parents & therapists
class SessionNotesPage extends StatefulWidget {
  final int teacherId;
  const SessionNotesPage({super.key, required this.teacherId});

  @override
  State<SessionNotesPage> createState() => _SessionNotesPageState();
}

class _SessionNotesPageState extends State<SessionNotesPage> {
  final _db = DatabaseHelper.instance;
  List<Map<String, dynamic>> _notes = [];
  List<Map<String, dynamic>> _students = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final notes = await _db.getNotesByTeacher(widget.teacherId);
    final students = await _db.getStudentsByTeacher(widget.teacherId);
    if (mounted) setState(() { _notes = notes; _students = students; _loading = false; });
  }

  @override
  Widget build(BuildContext context) {
    context.watch<LanguageProvider>();
    return Scaffold(
      backgroundColor: const Color(0xFFF1F8F5),
      appBar: AppBar(
        title: Text(translate('session_notes'), style: GoogleFonts.outfit(fontWeight: FontWeight.w700)),
        backgroundColor: const Color(0xFF283593),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF283593),
        onPressed: () => _showAddNoteDialog(context),
        icon: const Icon(Icons.add),
        label: Text(translate('add_note')),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _notes.isEmpty
              ? _emptyState()
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
                    itemCount: _notes.length,
                    itemBuilder: (_, i) => FadeInLeft(
                      delay: Duration(milliseconds: i * 50),
                      child: _buildNoteCard(_notes[i]),
                    ),
                  ),
                ),
    );
  }

  Widget _buildNoteCard(Map<String, dynamic> note) {
    final studentName = note['student_name'] as String? ?? '—';
    final noteText = note['note'] as String? ?? '—';
    final createdAt = note['created_at'] as String? ?? '—';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.indigo.withValues(alpha: 0.2)),
        boxShadow: [BoxShadow(color: Colors.indigo.withValues(alpha: 0.05), blurRadius: 10)],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const CircleAvatar(radius: 16, backgroundColor: Color(0xFFE8EAF6),
              child: Text('📝', style: TextStyle(fontSize: 14))),
          const SizedBox(width: 8),
          Expanded(child: Text(studentName,
              style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.w700,
                  color: const Color(0xFF283593)))),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 18),
            onPressed: () async {
              await _db.deleteTeacherNote(note['id'] as int);
              _load();
            },
          ),
        ]),
        const SizedBox(height: 8),
        Text(noteText, style: GoogleFonts.inter(fontSize: 13, height: 1.5)),
        const SizedBox(height: 6),
        Text(createdAt.length > 16 ? createdAt.substring(0, 16) : createdAt,
            style: const TextStyle(fontSize: 11, color: Colors.grey)),
      ]),
    );
  }

  Widget _emptyState() => Center(
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      const Text('📝', style: TextStyle(fontSize: 56)),
      const SizedBox(height: 12),
      Text(translate('no_notes_yet'), style: GoogleFonts.outfit(fontSize: 16, color: Colors.grey)),
      const SizedBox(height: 80),
    ]),
  );

  void _showAddNoteDialog(BuildContext context) {
    final noteCtrl = TextEditingController();
    Map<String, dynamic>? selectedStudent;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(translate('add_note'),
              style: GoogleFonts.outfit(fontWeight: FontWeight.w800)),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            DropdownButtonFormField<Map<String, dynamic>>(
              decoration: _deco(translate('student_profiles')),
              items: _students.map((s) => DropdownMenuItem(
                  value: s, child: Text(s['name'] as String))).toList(),
              onChanged: (v) => setLocal(() => selectedStudent = v),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: noteCtrl,
              maxLines: 4,
              decoration: _deco(translate('note_hint')),
            ),
          ]),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(translate('cancel'))),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF283593),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
              onPressed: () async {
                if (selectedStudent == null || noteCtrl.text.trim().isEmpty) return;
                await _db.insertTeacherNote({
                  'teacher_id': widget.teacherId,
                  'student_id': selectedStudent!['id'],
                  'student_name': selectedStudent!['name'],
                  'note': noteCtrl.text.trim(),
                  'created_at': DateTime.now().toIso8601String(),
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
