import 'package:flutter/material.dart';

import '../models/task.dart';
import '../theme.dart';

/// ໜ້າທີ 2: ໜ້າເພີ່ມວຽກ (Add Task) — ໃຊ້ແກ້ໄຂວຽກໄດ້ນຳ
/// ຖ້າສົ່ງ [task] ເຂົ້າມາ = ໂໝດແກ້ໄຂ, ຖ້າບໍ່ສົ່ງ = ໂໝດເພີ່ມໃໝ່
class AddTaskScreen extends StatefulWidget {
  final Task? task;

  const AddTaskScreen({super.key, this.task});

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  // TextEditingController ໃຊ້ອ່ານຂໍ້ຄວາມທີ່ຜູ້ໃຊ້ພິມ
  late final TextEditingController titleController;
  late final TextEditingController descriptionController;

  late String subject; // ວຽກທີ່ຕ້ອງເຮັດ ທີ່ເລືອກ
  late Priority priority; // ຄວາມສຳຄັນທີ່ເລືອກ
  String? titleError; // ຂໍ້ຄວາມເຕືອນ ເມື່ອບໍ່ປ້ອນຊື່ວຽກ
  DateTime? dueDay; // ວັນທີທີ່ເລືອກ
  TimeOfDay? dueTime; // ເວລາທີ່ເລືອກ (ບໍ່ໃສ່ກໍໄດ້)
  String? dueError; // ຂໍ້ຄວາມເຕືອນ ເມື່ອໃສ່ເວລາແຕ່ບໍ່ມີວັນທີ

  bool get isEditing => widget.task != null;

  @override
  void initState() {
    super.initState();
    // ໂໝດແກ້ໄຂ: ເອົາຂໍ້ມູນເກົ່າມາໃສ່ໃນຊ່ອງປ້ອນ
    final t = widget.task;
    titleController = TextEditingController(text: t?.title ?? '');
    descriptionController = TextEditingController(text: t?.description ?? '');
    dueDay = parseDue(t?.dueDate ?? '');
    if (dueDay != null && t!.dueDate.contains(':')) {
      dueTime = TimeOfDay.fromDateTime(dueDay!);
    }
    subject = t?.subject ?? subjects.first;
    priority = t?.priority ?? Priority.medium;
  }

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  bool get isVisit => visitSubjects.contains(subject); // ເປັນການນັດໝາຍ

  // ລວມວັນທີ ແລະ ເວລາ ເປັນຂໍ້ຄວາມດຽວ ເຊັ່ນ 15/12/2026 17:00
  String get _dueText {
    final d = dueDay, t = dueTime;
    if (d == null) return '';
    if (t == null) return formatDue(d).split(' ').first;
    return formatDue(DateTime(d.year, d.month, d.day, t.hour, t.minute));
  }

  // ຊ່ອງທີ 1: ເລືອກວັນທີຈາກປະຕິທິນ
  Future<void> _pickDate() async {
    final now = DateTime.now();
    final first = DateTime(now.year - 1);
    final last = DateTime(now.year + 5);
    final old = dueDay;
    final canReuse = old != null && !old.isBefore(first) && !old.isAfter(last);
    final date = await showDatePicker(
      context: context,
      initialDate: canReuse ? old : now,
      firstDate: first,
      lastDate: last,
      helpText: 'ເລືອກວັນທີ',
    );
    if (date == null || !mounted) return; // ກົດຍົກເລີກ
    setState(() {
      dueDay = date;
      dueError = null;
    });
  }

  // ຊ່ອງທີ 2: ເລືອກເວລາຈາກໂມງ 24 ຊົ່ວໂມງ
  Future<void> _pickTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: dueTime ?? TimeOfDay(hour: isVisit ? 9 : 17, minute: 0),
      helpText: 'ເລືອກເວລາ',
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (time == null || !mounted) return;
    setState(() => dueTime = time);
  }

  // ກວດຂໍ້ມູນ ແລ້ວສົ່ງວຽກກັບໄປໜ້າກ່ອນຜ່ານ Navigator.pop
  void _save() {
    final title = titleController.text.trim();
    if (title.isEmpty) {
      setState(() => titleError = 'ກະລຸນາປ້ອນຊື່ວຽກ');
      return; // ບໍ່ບັນທຶກ
    }
    if (dueDay == null && dueTime != null) {
      setState(() => dueError = 'ກະລຸນາເລືອກວັນທີນຳ');
      return;
    }
    final task = Task(
      title: title,
      description: descriptionController.text.trim(),
      dueDate: _dueText,
      subject: subject,
      priority: priority,
      isDone: widget.task?.isDone ?? false, // ແກ້ໄຂແລ້ວ ສະຖານະຄືເກົ່າ
    );
    Navigator.pop(context, task);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? 'ແກ້ໄຂວຽກ' : 'ເພີ່ມວຽກໃໝ່')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _label(Icons.title, 'ຊື່ວຽກ *'),
              TextField(
                controller: titleController,
                autofocus: !isEditing,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  hintText: 'ເຊັ່ນ: ສົ່ງບົດລາຍງານ',
                  prefixIcon: const Icon(Icons.edit_note),
                  errorText: titleError,
                ),
                onChanged: (_) {
                  if (titleError != null) setState(() => titleError = null);
                },
              ),
              const SizedBox(height: 20),
              _label(Icons.checklist, 'ວຽກທີ່ຕ້ອງເຮັດ'),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final s in subjects)
                    ChoiceChip(
                      label: Text(s),
                      selected: subject == s,
                      onSelected: (_) => setState(() => subject = s),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              _label(Icons.flag, 'ຄວາມສຳຄັນ'),
              Row(
                children: [
                  for (final p in Priority.values) ...[
                    Expanded(child: _priorityButton(p)),
                    if (p != Priority.values.last) const SizedBox(width: 8),
                  ],
                ],
              ),
              const SizedBox(height: 20),
              _label(Icons.notes, 'ລາຍລະອຽດ'),
              TextField(
                controller: descriptionController,
                maxLines: 4,
                decoration: const InputDecoration(
                  hintText: 'ລາຍລະອຽດຂອງວຽກ (ບໍ່ບັງຄັບ)',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 20),
              _label(Icons.event, isVisit ? 'ວັນທີ ແລະ ເວລານັດ' : 'ກຳນົດສົ່ງ'),
              // Row: ຊ່ອງວັນທີ + ຊ່ອງເວລາ
              Row(
                children: [
                  Expanded(
                    flex: 6,
                    child: _pickerField(
                      icon: Icons.calendar_today,
                      hint: 'ວັນທີ',
                      value: dueDay == null
                          ? null
                          : formatDue(dueDay!).split(' ').first,
                      onTap: _pickDate,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 5,
                    child: _pickerField(
                      icon: Icons.access_time,
                      hint: 'ເວລາ',
                      value: dueTime == null
                          ? null
                          : '${dueTime!.hour.toString().padLeft(2, '0')}:'
                                '${dueTime!.minute.toString().padLeft(2, '0')}',
                      onTap: _pickTime,
                    ),
                  ),
                ],
              ),
              if (dueError != null)
                Padding(
                  padding: const EdgeInsets.only(top: 6, left: 12),
                  child: Text(
                    dueError!,
                    style: TextStyle(
                      fontSize: 12,
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              Wrap(
                children: [
                  if (dueTime != null)
                    TextButton(
                      onPressed: () => setState(() {
                        dueTime = null;
                        dueError = null;
                      }),
                      child: const Text('ບໍ່ໃສ່ເວລາ'),
                    ),
                  if (dueDay != null)
                    TextButton(
                      onPressed: () => setState(() {
                        dueDay = null;
                        dueTime = null;
                      }),
                      child: const Text('ລຶບວັນທີ'),
                    ),
                ],
              ),
              const SizedBox(height: 32),
              // Row: ປຸ່ມຄູ່ ຍົກເລີກ + ບັນທຶກ
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                      label: const Text('ຍົກເລີກ'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _save,
                      icon: const Icon(Icons.save),
                      label: const Text('ບັນທຶກ'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Theme.of(context).colorScheme.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ຊ່ອງທີ່ກົດແລ້ວເປີດປະຕິທິນ ຫຼື ໂມງ (ພິມບໍ່ໄດ້ ຈຶ່ງບໍ່ມີຮູບແບບຜິດ)
  Widget _pickerField({
    required IconData icon,
    required String hint,
    required String? value,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: InputDecorator(
        isEmpty: value == null,
        decoration: InputDecoration(
          hintText: hint,
          prefixIcon: Icon(icon, size: 20),
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
        ),
        child: Text(value ?? '', maxLines: 1),
      ),
    );
  }

  // ປຸ່ມເລືອກຄວາມສຳຄັນ ມີສີຕາມລະດັບ
  Widget _priorityButton(Priority p) {
    final selected = priority == p;
    return GestureDetector(
      onTap: () => setState(() => priority = p),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: selected ? p.color : AppColors.of(context).card,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: p.color, width: 1.5),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: p.color.withValues(alpha: 0.35),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(p.icon, size: 18, color: selected ? Colors.white : p.color),
            const SizedBox(width: 4),
            Text(
              p.label,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: selected ? Colors.white : p.color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _label(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 4),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 6),
          Text(
            text,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
