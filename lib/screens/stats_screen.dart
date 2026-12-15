import 'package:flutter/material.dart';

import '../models/task.dart';
import '../theme.dart';

/// ໜ້າສະຖິຕິ: ເປີດຈາກປຸ່ມ "ເບິ່ງສະຖິຕິ" ທີ່ລຸ່ມຈໍຂອງໜ້າຫຼັກ
class StatsScreen extends StatelessWidget {
  final List<Task> tasks;
  const StatsScreen({super.key, required this.tasks});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ສະຖິຕິ')),
      body: StatsView(tasks: tasks),
    );
  }
}

/// ເນື້ອໃນຂອງໜ້າສະຖິຕິ:
/// ສະຫຼຸບວຽກທີ່ເຮັດແລ້ວ ແຍກຕາມວິຊາ ແລະ ຄວາມສຳຄັນ
/// ໃຊ້ StatelessWidget ເພາະພຽງແຕ່ສະແດງຂໍ້ມູນທີ່ສົ່ງມາຈາກໜ້າຫຼັກ
class StatsView extends StatelessWidget {
  final List<Task> tasks;

  /// [today] ໃຊ້ສຳລັບທົດສອບ; ປົກກະຕິແມ່ນວັນທີປັດຈຸບັນ
  final DateTime? today;

  const StatsView({super.key, required this.tasks, this.today});

  /// ອ່ານວັນທີແບບ dd/MM/yyyy; ຖ້າອ່ານບໍ່ໄດ້ ຄືນ null
  static DateTime? parseDate(String text) {
    final parts = text.trim().split('/');
    if (parts.length != 3) return null;
    final d = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    final y = int.tryParse(parts[2]);
    if (d == null || m == null || y == null) return null;
    if (m < 1 || m > 12 || d < 1 || d > 31) return null;
    return DateTime(y, m, d);
  }

  @override
  Widget build(BuildContext context) {
    final now = today ?? DateTime.now();
    final startOfToday = DateTime(now.year, now.month, now.day);

    final total = tasks.length;
    final done = tasks.where((t) => t.isDone).length;
    final pending = total - done;
    final overdue = tasks.where((t) {
      final due = parseDate(t.dueDate);
      return !t.isDone && due != null && due.isBefore(startOfToday);
    }).length;

    // ນັບວຽກຕາມວິຊາ (ສະເພາະວິຊາທີ່ມີວຽກ) ຮຽງຕາມລຳດັບໃນລາຍຊື່ວິຊາ
    final bySubject = <String, List<Task>>{};
    for (final t in tasks) {
      bySubject.putIfAbsent(t.subject, () => []).add(t);
    }
    final subjectNames = bySubject.keys.toList()
      ..sort((a, b) {
        final ia = subjects.indexOf(a);
        final ib = subjects.indexOf(b);
        return (ia < 0 ? 99 : ia).compareTo(ib < 0 ? 99 : ib);
      });

    return total == 0
        ? _emptyState(context)
        : ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _OverviewCard(total: total, done: done),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _CountTile(
                      label: 'ຍັງບໍ່ແລ້ວ',
                      value: pending,
                      icon: Icons.pending_actions,
                      color: const Color(0xFFFB8C00),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _CountTile(
                      label: 'ເລີຍກຳນົດ',
                      value: overdue,
                      icon: Icons.event_busy,
                      color: const Color(0xFFE53935),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              _SectionTitle(icon: Icons.menu_book, text: 'ຕາມວິຊາ'),
              _Panel(
                children: [
                  for (final name in subjectNames)
                    _ProgressRow(
                      label: name,
                      done: bySubject[name]!.where((t) => t.isDone).length,
                      total: bySubject[name]!.length,
                    ),
                ],
              ),
              const SizedBox(height: 20),
              _SectionTitle(
                icon: Icons.flag,
                text: 'ວຽກທີ່ຍັງເຫຼືອ ຕາມຄວາມສຳຄັນ',
              ),
              _Panel(
                children: [
                  for (final p in Priority.values.reversed)
                    _PriorityRow(
                      priority: p,
                      count: tasks
                          .where((t) => !t.isDone && t.priority == p)
                          .length,
                      max: pending,
                    ),
                ],
              ),
            ],
          );
  }

  Widget _emptyState(BuildContext context) {
    final c = AppColors.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.bar_chart, size: 72, color: c.muted),
          const SizedBox(height: 12),
          Text(
            'ຍັງບໍ່ມີວຽກ ໃຫ້ນັບສະຖິຕິ',
            style: TextStyle(fontSize: 18, color: c.muted),
          ),
        ],
      ),
    );
  }
}

/// ກອບສະຫຼຸບ: ວົງມົນສະແດງເປີເຊັນວຽກທີ່ເຮັດແລ້ວ
class _OverviewCard extends StatelessWidget {
  final int total;
  final int done;
  const _OverviewCard({required this.total, required this.done});

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final ratio = total == 0 ? 0.0 : done / total;
    final allDone = done == total;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: c.summaryGradient),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          // ວົງມົນເຕີມຂຶ້ນເທື່ອລະໜ້ອຍ ເມື່ອເປີດໜ້າ
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: ratio),
            duration: const Duration(milliseconds: 800),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) => SizedBox(
              width: 96,
              height: 96,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CircularProgressIndicator(
                    value: value,
                    strokeWidth: 10,
                    strokeCap: StrokeCap.round,
                    backgroundColor: c.card,
                    color: allDone ? Colors.green : null,
                  ),
                  Center(
                    child: Text(
                      '${(value * 100).round()}%',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: c.heading,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  allDone ? 'ເຮັດຄົບທຸກວຽກແລ້ວ' : 'ຄວາມຄືບໜ້າທັງໝົດ',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: c.heading,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'ເຮັດແລ້ວ $done ຈາກ $total ວຽກ',
                  style: TextStyle(color: c.subHeading),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// ກ່ອງຕົວເລກນ້ອຍ (ຍັງບໍ່ແລ້ວ / ເລີຍກຳນົດ)
class _CountTile extends StatelessWidget {
  final String label;
  final int value;
  final IconData icon;
  final Color color;
  const _CountTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.border),
      ),
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Text(label, style: TextStyle(color: c.muted)),
          ),
          Text(
            '$value',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: value > 0 ? color : c.muted,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final IconData icon;
  final String text;
  const _SectionTitle({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 8),
          Text(
            text,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: c.text,
            ),
          ),
        ],
      ),
    );
  }
}

/// ກອບສີຂາວທີ່ຫໍ່ແຖວຂໍ້ມູນ
class _Panel extends StatelessWidget {
  final List<Widget> children;
  const _Panel({required this.children});

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.border),
      ),
      child: Column(children: children),
    );
  }
}

/// ແຖບນອນທີ່ເລື່ອນເຕັມຂຶ້ນ ເມື່ອເປີດໜ້າ
class _Bar extends StatelessWidget {
  final double value;
  final Color color;
  const _Bar({required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value),
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOutCubic,
      builder: (context, v, _) => ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: LinearProgressIndicator(
          value: v,
          minHeight: 10,
          color: color,
          backgroundColor: c.tint,
        ),
      ),
    );
  }
}

/// ແຖວຂອງວິຊາ: ຊື່ວິຊາ + ແຖບ + "ເຮັດແລ້ວ/ທັງໝົດ"
class _ProgressRow extends StatelessWidget {
  final String label;
  final int done;
  final int total;
  const _ProgressRow({
    required this.label,
    required this.done,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final complete = done == total;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(label, style: TextStyle(color: c.text)),
              ),
              Text(
                '$done/$total',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: complete ? Colors.green : c.subHeading,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          _Bar(
            value: total == 0 ? 0 : done / total,
            color: complete
                ? Colors.green
                : Theme.of(context).colorScheme.primary,
          ),
        ],
      ),
    );
  }
}

/// ແຖວຂອງຄວາມສຳຄັນ: ສີຕາມລະດັບ + ຈຳນວນວຽກທີ່ຍັງເຫຼືອ
class _PriorityRow extends StatelessWidget {
  final Priority priority;
  final int count;
  final int max;
  const _PriorityRow({
    required this.priority,
    required this.count,
    required this.max,
  });

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Icon(priority.icon, size: 18, color: priority.color),
          const SizedBox(width: 6),
          SizedBox(
            width: 34,
            child: Text(priority.label, style: TextStyle(color: c.text)),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _Bar(
              value: max == 0 ? 0 : count / max,
              color: priority.color,
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 52,
            child: Text(
              '$count ວຽກ',
              textAlign: TextAlign.right,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: count > 0 ? priority.color : c.muted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
