import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../database/database_helper.dart';

/// 📅 Session History Page — per-child therapy session log with add/edit
class SessionHistoryPage extends StatefulWidget {
  final int childId;
  final String childName;
  const SessionHistoryPage({super.key, required this.childId, required this.childName});

  @override
  State<SessionHistoryPage> createState() => _SessionHistoryPageState();
}

class _SessionHistoryPageState extends State<SessionHistoryPage> {
  final _db = DatabaseHelper.instance;
  List<Map<String, dynamic>> _sessions = [];
  bool _loading = true;

  static const _purple = Color(0xFF7C4DFF);

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() => _loading = true);
    final s = await _db.getSessionsByChild(widget.childId);
    if (mounted) setState(() { _sessions = s; _loading = false; });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFFF0F4FF),
    appBar: _appBar(),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: () => _showSessionDialog(),
      backgroundColor: _purple,
      icon: const Icon(Icons.add, color: Colors.white),
      label: Text('Add Session', style: GoogleFonts.outfit(
          color: Colors.white, fontWeight: FontWeight.w600)),
    ),
    body: _loading
        ? const Center(child: CircularProgressIndicator(color: _purple))
        : _sessions.isEmpty
            ? _empty()
            : ListView.builder(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 100),
                itemCount: _sessions.length,
                itemBuilder: (_, i) => _sessionCard(_sessions[i]),
              ),
  );

  AppBar _appBar() => AppBar(
    flexibleSpace: Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [_purple, Color(0xFF191654)],
          begin: Alignment.topLeft, end: Alignment.bottomRight,
        ),
      ),
    ),
    leading: IconButton(
      icon: const Icon(Icons.arrow_back, color: Colors.white),
      onPressed: () => Navigator.pop(context),
    ),
    title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Session History', style: GoogleFonts.outfit(
          fontSize: 17, fontWeight: FontWeight.w700, color: Colors.white)),
      Text(widget.childName, style: const TextStyle(fontSize: 12, color: Colors.white70)),
    ]),
    backgroundColor: Colors.transparent,
    elevation: 0,
  );

  Widget _sessionCard(Map<String, dynamic> s) {
    final accuracy = (s['accuracy'] as double?) ?? 0.0;
    final color = accuracy >= 70
        ? const Color(0xFF43A047)
        : accuracy >= 50
            ? const Color(0xFFFF9800)
            : const Color(0xFFE53935);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(
          color: Colors.black.withValues(alpha: 0.05),
          blurRadius: 10, offset: const Offset(0, 3),
        )],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: _purple.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(s['date'] as String,
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: _purple)),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text('${accuracy.toStringAsFixed(0)}%',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: color)),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () => _showSessionDialog(existing: s),
            child: const Icon(Icons.edit_outlined, size: 18, color: Colors.grey),
          ),
        ]),
        const SizedBox(height: 8),
        Text(s['activity'] as String,
            style: GoogleFonts.outfit(fontSize: 15, fontWeight: FontWeight.w700)),
        if ((s['notes'] as String).isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(s['notes'] as String,
              style: const TextStyle(fontSize: 12, color: Colors.grey)),
        ],
      ]),
    );
  }

  Widget _empty() => Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
    const Text('📋', style: TextStyle(fontSize: 48)),
    const SizedBox(height: 12),
    Text('No sessions yet', style: GoogleFonts.outfit(
        fontSize: 16, color: Colors.grey, fontWeight: FontWeight.w600)),
  ]));

  void _showSessionDialog({Map<String, dynamic>? existing}) {
    final activityCtrl = TextEditingController(text: existing?['activity'] as String? ?? '');
    final accuracyCtrl = TextEditingController(
        text: existing != null ? (existing['accuracy'] as double).toStringAsFixed(0) : '');
    final notesCtrl = TextEditingController(text: existing?['notes'] as String? ?? '');
    final isEdit = existing != null;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(isEdit ? 'Edit Session' : 'New Session',
              style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 16),
          _field(activityCtrl, 'Activity (e.g. Facial emotion test)'),
          const SizedBox(height: 10),
          _field(accuracyCtrl, 'Accuracy %', type: TextInputType.number),
          const SizedBox(height: 10),
          _field(notesCtrl, 'Therapist notes', maxLines: 3),
          const SizedBox(height: 16),
          Row(children: [
            if (isEdit) TextButton(
              onPressed: () async {
                await _db.deleteSession(existing!['id'] as int);
                if (ctx.mounted) Navigator.pop(ctx);
                _load();
              },
              child: const Text('Delete', style: TextStyle(color: Colors.red)),
            ),
            const Spacer(),
            ElevatedButton(
              onPressed: () async {
                final data = {
                  'child_id': widget.childId,
                  'activity': activityCtrl.text.trim(),
                  'accuracy': double.tryParse(accuracyCtrl.text) ?? 0.0,
                  'notes': notesCtrl.text.trim(),
                  'date': DateTime.now().toIso8601String().substring(0, 10),
                };
                if (isEdit) await _db.updateSession(existing!['id'] as int, data);
                else await _db.insertSession(data);
                if (ctx.mounted) Navigator.pop(ctx);
                _load();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: _purple,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(isEdit ? 'Update' : 'Save',
                  style: const TextStyle(color: Colors.white)),
            ),
          ]),
        ]),
      ),
    );
  }

  Widget _field(TextEditingController ctrl, String hint,
      {TextInputType type = TextInputType.text, int maxLines = 1}) =>
      TextField(
        controller: ctrl,
        keyboardType: type,
        maxLines: maxLines,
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
