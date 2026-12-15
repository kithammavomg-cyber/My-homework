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
  late final TextEditingController dueDateController;

  late String subject; // ວິຊາທີ່ເລືອກ
  late Priority priority; // ຄວາມສຳຄັນທີ່ເລືອກ
  String? titleError; // ຂໍ້ຄວາມເຕືອນ ເມື່ອບໍ່ປ້ອນຊື່ວຽກ

  bool get isEditing => widget.task != null;

  @override
  void initState() {
    super.initState();
    // ໂໝດແກ້ໄຂ: ເອົາຂໍ້ມູນເກົ່າມາໃສ່ໃນຊ່ອງປ້ອນ
    final t = widget.task;
    titleController = TextEditingController(text: t?.title ?? '');
    descriptionController = TextEditingController(text: t?.description ?? '');
    dueDateController = TextEditingController(text: t?.dueDate ?? '');
    subject = t?.subject ?? subjects.first;
    priority = t?.priority ?? Priority.medium;
  }

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    dueDateController.dispose();
    super.dispose();
  }

  // ເລືອກວັນທີຈາກປະຕິທິນ ແລ້ວໃສ່ໃນຊ່ອງກຳນົດສົ່ງ (ຮູບແບບ 15/12/2026)
  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
      helpText: 'ເລືອກກຳນົດສົ່ງ',
    );
    if (picked != null) {
      String two(int n) => n.toString().padLeft(2, '0');
      dueDateController.text =
          '${two(picked.day)}/${two(picked.month)}/${picked.year}';
    }
  }

  // ກວດຂໍ້ມູນ ແລ້ວສົ່ງວຽກກັບໄປໜ້າກ່ອນຜ່ານ Navigator.pop
  void _save() {
    final title = titleController.text.trim();
    if (title.isEmpty) {
      setState(() => titleError = 'ກະລຸນາປ້ອນຊື່ວຽກ');
      return; // ບໍ່ບັນທຶກ
    }
    final task = Task(
      title: title,
      description: descriptionController.text.trim(),
      dueDate: dueDateController.text.trim(),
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
              _label(Icons.menu_book, 'ວິຊາ'),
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
              _label(Icons.event, 'ກຳນົດສົ່ງ'),
              TextField(
                controller: dueDateController,
                keyboardType: TextInputType.datetime,
                decoration: InputDecoration(
                  hintText: 'ເຊັ່ນ: 15/12/2026',
                  prefixIcon: const Icon(Icons.calendar_today),
                  suffixIcon: IconButton(
                    tooltip: 'ເລືອກຈາກປະຕິທິນ',
                    icon: const Icon(Icons.edit_calendar),
                    onPressed: _pickDate,
                  ),
                ),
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
