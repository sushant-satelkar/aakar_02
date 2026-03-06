import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../database/database_helper.dart';

/// 🎯 Therapy Goals Page — goal tracking with animated progress bars
class TherapyGoalsPage extends StatefulWidget {
  final int childId;
  final String childName;
  const TherapyGoalsPage({super.key, required this.childId, required this.childName});

  @override
  State<TherapyGoalsPage> createState() => _TherapyGoalsPageState();
}

class _TherapyGoalsPageState extends State<TherapyGoalsPage> {
  final _db = DatabaseHelper.instance;
  List<Map<String, dynamic>> _goals = [];
  bool _loading = true;

  static const _cyan = Color(0xFF00BCD4);

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() => _loading = true);
    final g = await _db.getGoalsByChild(widget.childId);
    if (mounted) setState(() { _goals = g; _loading = false; });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFFF0F4FF),
    appBar: AppBar(
      flexibleSpace: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [_cyan, Color(0xFF191654)],
            begin: Alignment.topLeft, end: Alignment.bottomRight,
          ),
        ),
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.white),
        onPressed: () => Navigator.pop(context),
      ),
      title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Therapy Goals', style: GoogleFonts.outfit(
            fontSize: 17, fontWeight: FontWeight.w700, color: Colors.white)),
        Text(widget.childName, style: const TextStyle(fontSize: 12, color: Colors.white70)),
      ]),
      backgroundColor: Colors.transparent,
      elevation: 0,
    ),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: () => _showGoalDialog(),
      backgroundColor: _cyan,
      icon: const Icon(Icons.add, color: Colors.white),
      label: Text('Add Goal', style: GoogleFonts.outfit(
          color: Colors.white, fontWeight: FontWeight.w600)),
    ),
    body: _loading
        ? const Center(child: CircularProgressIndicator(color: _cyan))
        : _goals.isEmpty
            ? _empty()
            : ListView.builder(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 100),
                itemCount: _goals.length,
                itemBuilder: (_, i) => _goalCard(_goals[i]),
              ),
  );

  Widget _goalCard(Map<String, dynamic> g) {
    final target = (g['target_pct'] as double?) ?? 90.0;
    final current = (g['current_pct'] as double?) ?? 0.0;
    final completed = (g['completed'] as int?) == 1;
    final progress = (current / target).clamp(0.0, 1.0);
    final color = completed
        ? const Color(0xFF43A047)
        : progress >= 0.8
            ? const Color(0xFF00BCD4)
            : progress >= 0.5
                ? const Color(0xFFFF9800)
                : const Color(0xFF7C4DFF);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [BoxShadow(
          color: color.withValues(alpha: 0.1),
          blurRadius: 10, offset: const Offset(0, 4),
        )],
        border: completed
            ? Border.all(color: const Color(0xFF43A047).withValues(alpha: 0.4), width: 1.5)
            : null,
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Text(g['goal_name'] as String,
              style: GoogleFonts.outfit(
                  fontSize: 15, fontWeight: FontWeight.w700,
                  decoration: completed ? TextDecoration.lineThrough : null))),
          if (completed)
            const Icon(Icons.check_circle_rounded, color: Color(0xFF43A047), size: 22)
          else
            GestureDetector(
              onTap: () => _showGoalDialog(existing: g),
              child: const Icon(Icons.edit_outlined, size: 18, color: Colors.grey),
            ),
        ]),
        const SizedBox(height: 10),
        Row(children: [
          Text('${current.toStringAsFixed(0)}%',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: color)),
          Text(' / ${target.toStringAsFixed(0)}% target',
              style: const TextStyle(fontSize: 12, color: Colors.grey)),
        ]),
        const SizedBox(height: 8),
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.0, end: progress),
          duration: const Duration(milliseconds: 800),
          curve: Curves.easeOutCubic,
          builder: (_, v, __) => ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: v, minHeight: 10,
              backgroundColor: color.withValues(alpha: 0.15),
              valueColor: AlwaysStoppedAnimation(color),
            ),
          ),
        ),
        if (!completed) ...[
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () async {
                await _db.updateGoal(g['id'] as int, {'completed': 1, 'current_pct': target});
                _load();
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF43A047),
                side: const BorderSide(color: Color(0xFF43A047)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text('Mark as Completed'),
            ),
          ),
        ],
      ]),
    );
  }

  Widget _empty() => Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
    const Text('🎯', style: TextStyle(fontSize: 48)),
    const SizedBox(height: 12),
    Text('No goals set yet', style: GoogleFonts.outfit(
        fontSize: 16, color: Colors.grey, fontWeight: FontWeight.w600)),
  ]));

  void _showGoalDialog({Map<String, dynamic>? existing}) {
    final nameCtrl = TextEditingController(text: existing?['goal_name'] as String? ?? '');
    final targetCtrl = TextEditingController(
        text: existing != null ? (existing['target_pct'] as double).toStringAsFixed(0) : '90');
    final currentCtrl = TextEditingController(
        text: existing != null ? (existing['current_pct'] as double).toStringAsFixed(0) : '0');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(existing != null ? 'Edit Goal' : 'New Goal',
              style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 16),
          _field(nameCtrl, 'Goal name (e.g. Recognize Happy)'),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(child: _field(targetCtrl, 'Target %', type: TextInputType.number)),
            const SizedBox(width: 10),
            Expanded(child: _field(currentCtrl, 'Current %', type: TextInputType.number)),
          ]),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () async {
                final data = {
                  'child_id': widget.childId,
                  'goal_name': nameCtrl.text.trim(),
                  'target_pct': double.tryParse(targetCtrl.text) ?? 90.0,
                  'current_pct': double.tryParse(currentCtrl.text) ?? 0.0,
                  'completed': 0,
                };
                if (existing != null) await _db.updateGoal(existing['id'] as int, data);
                else await _db.insertGoal(data);
                if (ctx.mounted) Navigator.pop(ctx);
                _load();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: _cyan,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: Text(existing != null ? 'Update' : 'Save Goal',
                  style: const TextStyle(color: Colors.white, fontSize: 15)),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _field(TextEditingController ctrl, String hint,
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
