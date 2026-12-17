import 'package:flutter/material.dart';

import '../models/task.dart';
import '../theme.dart';
import 'add_task_screen.dart';

/// ໜ້າທີ 3: ໜ້າລາຍລະອຽດ (Task Detail)
class DetailScreen extends StatefulWidget {
  final Task task;

  const DetailScreen({super.key, required this.task});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  // ໄປໜ້າແກ້ໄຂ (ໃຊ້ໜ້າເພີ່ມວຽກ) ແລ້ວເອົາຂໍ້ມູນໃໝ່ມາໃສ່ວຽກເດີມ
  Future<void> _edit() async {
    final Task? edited = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => AddTaskScreen(task: widget.task)),
    );
    if (edited == null || !mounted) return;
    setState(() {
      final t = widget.task;
      t.title = edited.title;
      t.description = edited.description;
      t.dueDate = edited.dueDate;
      t.subject = edited.subject;
      t.priority = edited.priority;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text('ບັນທຶກການແກ້ໄຂແລ້ວ'),
      ),
    );
  }

  // ຖາມຢືນຢັນກ່ອນລຶບ ເພາະກູ້ຄືນບໍ່ໄດ້
  Future<void> _confirmDelete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(
          Icons.warning_amber_rounded,
          color: Colors.red,
          size: 40,
        ),
        title: const Text('ລຶບວຽກນີ້ບໍ?'),
        content: Text('"${widget.task.title}" ຈະຖືກລຶບ ແລະ ກູ້ຄືນບໍ່ໄດ້.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('ຍົກເລີກ'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('ລຶບ'),
          ),
        ],
      ),
    );
    if (ok == true && mounted) {
      Navigator.pop(context, 'delete'); // ບອກໜ້າຫຼັກໃຫ້ລຶບວຽກ
    }
  }

  @override
  Widget build(BuildContext context) {
    final task = widget.task;
    final statusColor = task.isDone ? Colors.green : Colors.orange;
    final c = AppColors.of(context);

    return Scaffold(
      // AppBar ມີປຸ່ມກັບຄືນໃຫ້ອັດຕະໂນມັດ
      appBar: AppBar(
        title: const Text('ລາຍລະອຽດວຽກ'),
        actions: [
          IconButton(
            tooltip: 'ແກ້ໄຂວຽກ',
            icon: const Icon(Icons.edit),
            onPressed: _edit,
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ຊື່ວຽກ ຕົວໃຫຍ່
              // Hero: ຮັບຊື່ວຽກທີ່ບິນມາຈາກໜ້າຫຼັກ
              Hero(
                tag: task,
                child: Material(
                  type: MaterialType.transparency,
                  child: Text(
                    task.title,
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: c.heading,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // ປ້າຍສະຖານະ + ປ້າຍຄວາມສຳຄັນ
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _badge(
                    task.isDone ? Icons.check_circle : Icons.schedule,
                    task.isDone ? 'ເຮັດແລ້ວ' : 'ຍັງບໍ່ແລ້ວ',
                    statusColor,
                  ),
                  _badge(
                    task.priority.icon,
                    'ສຳຄັນ${task.priority.label}',
                    task.priority.color,
                  ),
                ],
              ),
              const SizedBox(height: 20),
              // Container ກອບລາຍລະອຽດ
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: c.card,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: c.border),
                  boxShadow: c.isDark
                      ? null
                      : [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.06),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _infoRow(Icons.checklist, 'ວຽກທີ່ຕ້ອງເຮັດ', task.subject),
                    const Divider(height: 28),
                    _infoRow(
                      Icons.notes,
                      'ລາຍລະອຽດ',
                      task.description.isEmpty
                          ? 'ບໍ່ມີລາຍລະອຽດ'
                          : task.description,
                    ),
                    const Divider(height: 28),
                    _infoRow(
                      Icons.event,
                      task.isVisit ? 'ເວລານັດ' : 'ກຳນົດສົ່ງ',
                      task.dueDate.isEmpty ? 'ບໍ່ໄດ້ກຳນົດ' : task.dueDate,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              // ປຸ່ມປ່ຽນສະຖານະ
              OutlinedButton.icon(
                onPressed: () => setState(() => task.isDone = !task.isDone),
                icon: Icon(task.isDone ? Icons.undo : Icons.check),
                label: Text(
                  task.isDone ? 'ໝາຍວ່າຍັງບໍ່ແລ້ວ' : 'ໝາຍວ່າເຮັດແລ້ວ',
                ),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // ປຸ່ມລຶບວຽກ ສີແດງ
              ElevatedButton.icon(
                onPressed: _confirmDelete,
                icon: const Icon(Icons.delete_outline),
                label: const Text('ລຶບວຽກ'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ປ້າຍມົນໆ ມີໄອຄອນ ແລະ ສີ
  Widget _badge(IconData icon, String text, Color color) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 6),
          Text(
            text,
            style: TextStyle(color: color, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    final c = AppColors.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: c.tint,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: c.subHeading, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: TextStyle(fontSize: 13, color: c.muted)),
              const SizedBox(height: 2),
              Text(
                value,
                style: TextStyle(fontSize: 16, height: 1.5, color: c.text),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
