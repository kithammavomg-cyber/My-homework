import 'package:flutter/material.dart';

import '../models/task.dart';
import '../services/task_storage.dart';
import '../services/reminders.dart';
import '../theme.dart';
import 'add_task_screen.dart';
import 'detail_screen.dart';
import 'stats_screen.dart';

/// ຕົວກັ່ນຕອງລາຍການວຽກ
enum TaskFilter {
  all('ທັງໝົດ', Icons.list_alt),
  pending('ຍັງບໍ່ແລ້ວ', Icons.pending_actions),
  done('ເຮັດແລ້ວ', Icons.task_alt);

  final String label;
  final IconData icon;
  const TaskFilter(this.label, this.icon);
}

/// ໜ້າທີ 1: ໜ້າຫຼັກ (Home)
/// ໃຊ້ StatefulWidget ເພາະລາຍການວຽກປ່ຽນແປງໄດ້ (ເພີ່ມ, ໝາຍ, ແກ້ໄຂ, ລຶບ)
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // ວຽກທັງໝົດເກັບໄວ້ໃນ List ແລະ ບັນທຶກລົງເຄື່ອງທຸກຄັ້ງທີ່ປ່ຽນ
  List<Task> tasks = [];
  bool isLoading = true;

  final searchController = TextEditingController();
  String searchText = '';
  TaskFilter filter = TaskFilter.all;

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  // ອ່ານວຽກຈາກເຄື່ອງ; ເປີດເທື່ອທຳອິດຈະມີວຽກຕົວຢ່າງ
  Future<void> _loadTasks() async {
    final saved = await TaskStorage.load();
    setState(() {
      tasks = saved ?? _sampleTasks();
      isLoading = false;
    });
    Reminders.sync(tasks); // ຕັ້ງແຈ້ງເຕືອນຄືນທຸກເທື່ອທີ່ເປີດແອັບ
  }

  List<Task> _sampleTasks() => [
    Task(
      title: 'ສົ່ງບົດລາຍງານ Flutter',
      description: 'ຂຽນບົດລາຍງານໂຄງການ To-do List ແລະ ກະກຽມສະໄລນຳສະເໜີ',
      dueDate: '15/12/2026',
      subject: 'ໂປຣແກຣມມິງ',
      priority: Priority.high,
    ),
    Task(
      title: 'ເຮັດແບບຝຶກຫັດຄະນິດສາດ',
      description: 'ບົດທີ 3 ຂໍ້ 1 - 10',
      dueDate: '12/12/2026',
      subject: 'ຄະນິດສາດ',
    ),
    Task(
      title: 'ອ່ານປຶ້ມພາສາອັງກິດ',
      description: 'ອ່ານບົດທີ 5 ແລະ ສະຫຼຸບຄຳສັບໃໝ່',
      dueDate: '10/12/2026',
      subject: 'ພາສາອັງກິດ',
      priority: Priority.low,
      isDone: true,
    ),
  ];

  // ອັບເດດໜ້າຈໍ ແລະ ບັນທຶກລົງເຄື່ອງ
  Future<void> _update(VoidCallback change) {
    setState(change);
    return TaskStorage.save(tasks);
  }

  // ຫຼັງເພີ່ມ ຫຼື ປ່ຽນກຳນົດ: ເຕືອນທັນທີຖ້າໃກ້ເວລາ ແລະ ຂໍສິດເຕືອນກົງເວລາ
  Future<void> _afterDueChanged(Task task) async {
    await Reminders.notifyIfUrgent(task);
    if (task.dueDate.isEmpty || !await Reminders.shouldAskExact()) return;
    if (!mounted) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.alarm, size: 40),
        title: const Text('ໃຫ້ເຕືອນກົງເວລາບໍ?'),
        content: const Text(
          'ໂທລະສັບຈະເປີດໜ້າຕັ້ງຄ່າ. ກະລຸນາເປີດສິດ '
          '"ໂມງປຸກ ແລະ ການເຕືອນ" ໃຫ້ My homework. '
          'ຖ້າບໍ່ເປີດ ແອັບຍັງເຕືອນຢູ່ ແຕ່ອາດຊ້າ.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('ບໍ່ຕ້ອງ'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('ໄປຕັ້ງຄ່າ'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await Reminders.requestExact();
    await Reminders.sync(tasks); // ຕັ້ງຄືນໃຫ້ກົງເວລາ
  }

  // ນັບວຽກທີ່ຍັງບໍ່ແລ້ວ
  int get remaining => tasks.where((t) => !t.isDone).length;

  // ວຽກທີ່ຜ່ານການຄົ້ນຫາ ແລະ ກັ່ນຕອງ
  List<Task> get visibleTasks {
    final q = searchText.trim().toLowerCase();
    return tasks.where((t) {
      final matchFilter = switch (filter) {
        TaskFilter.all => true,
        TaskFilter.pending => !t.isDone,
        TaskFilter.done => t.isDone,
      };
      final matchSearch =
          q.isEmpty ||
          t.title.toLowerCase().contains(q) ||
          t.description.toLowerCase().contains(q) ||
          t.subject.toLowerCase().contains(q);
      return matchFilter && matchSearch;
    }).toList();
  }

  // ໄປໜ້າເພີ່ມວຽກ ແລະ ຮັບວຽກໃໝ່ກັບມາຜ່ານ Navigator.pop
  Future<void> _openAddTask() async {
    final Task? newTask = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AddTaskScreen()),
    );
    if (newTask != null) {
      final saving = _update(() => tasks.insert(0, newTask));
      _showMessage('ເພີ່ມວຽກ "${newTask.title}" ແລ້ວ', Icons.check_circle);
      await saving;
      await _afterDueChanged(newTask);
    }
  }

  // ໄປໜ້າລາຍລະອຽດ; ຖ້າກັບມາພ້ອມ 'delete' ໃຫ້ລຶບວຽກອອກ
  Future<void> _openDetail(Task task) async {
    final before = (task.dueDate, task.subject);
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => DetailScreen(task: task)),
    );
    if (result == 'delete') {
      _deleteWithUndo(task);
    } else {
      // ອາດມີການແກ້ໄຂ ຫຼື ປ່ຽນສະຖານະໃນໜ້າລາຍລະອຽດ
      await _update(() {});
      if (before != (task.dueDate, task.subject)) await _afterDueChanged(task);
    }
  }

  // ລຶບວຽກ ແລະ ໃຫ້ກົດ "ກູ້ຄືນ" ໄດ້ໃນ SnackBar
  void _deleteWithUndo(Task task) {
    final index = tasks.indexOf(task);
    if (index < 0) return;
    _update(() => tasks.removeAt(index));
    _showMessage(
      'ລຶບວຽກ "${task.title}" ແລ້ວ',
      Icons.delete,
      action: SnackBarAction(
        label: 'ກູ້ຄືນ',
        textColor: Colors.amberAccent,
        onPressed: () =>
            _update(() => tasks.insert(index.clamp(0, tasks.length), task)),
      ),
    );
  }

  void _showMessage(String text, IconData icon, {SnackBarAction? action}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          action: action,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          content: Row(
            children: [
              Icon(icon, color: Colors.white),
              const SizedBox(width: 10),
              Expanded(child: Text(text)),
            ],
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(
        leading: const Icon(Icons.task_alt),
        title: const Text('ວຽກຂອງຂ້ອຍ'),
        actions: [
          // ປຸ່ມສະຫຼັບ ໂໝດແຈ້ງ / ໂໝດມືດ (ໝຸນໄອຄອນເວລາປ່ຽນ)
          IconButton(
            tooltip: isDark ? 'ໂໝດແຈ້ງ' : 'ໂໝດມືດ',
            onPressed: () => toggleTheme(context),
            icon: AnimatedSwitcher(
              duration: const Duration(milliseconds: 400),
              transitionBuilder: (child, anim) => RotationTransition(
                turns: Tween(begin: 0.5, end: 1.0).animate(anim),
                child: FadeTransition(opacity: anim, child: child),
              ),
              child: Icon(
                isDark ? Icons.light_mode : Icons.dark_mode,
                key: ValueKey(isDark),
              ),
            ),
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : _buildTasksTab(),
      // ປຸ່ມມຸມລຸ່ມຂວາ (ນິ້ວໂປ້ກົດເຖິງງ່າຍ): ເພີ່ມວຽກ ແລະ ກ້ອງມັນແມ່ນ ເບິ່ງສະຖິຕິ
      // IntrinsicWidth: ສອງປຸ່ມກວ້າງເທົ່າກັນ ແລະ ຢູ່ມຸມຂວາ
      floatingActionButton: IntrinsicWidth(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FloatingActionButton.extended(
              heroTag: 'add',
              onPressed: _openAddTask,
              icon: const Icon(Icons.add),
              label: const Text('ເພີ່ມວຽກ'),
            ),
            const SizedBox(height: 12),
            FloatingActionButton.extended(
              heroTag: 'stats',
              onPressed: isLoading ? null : _openStats,
              icon: const Icon(Icons.bar_chart),
              label: const Text('ເບິ່ງສະຖິຕິ'),
            ),
          ],
        ),
      ),
    );
  }

  // ເປີດໜ້າສະຖິຕິ
  void _openStats() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => StatsScreen(tasks: tasks)),
    );
  }

  // ໜ້າຫຼັກ: ກອບສະຫຼຸບ, ຄົ້ນຫາ/ກັ່ນຕອງ ແລະ ລາຍການວຽກ
  Widget _buildTasksTab() {
    return Column(
      key: const ValueKey('tasks'),
      children: [
        _buildSummary(),
        _buildSearchAndFilter(),
        Expanded(
          // ປ່ຽນຕົວກັ່ນຕອງ ຫຼື ຄົ້ນຫາ → ລາຍການຄ່ອຍໆປ່ຽນ
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: KeyedSubtree(
              key: ValueKey('${filter.name}|$searchText|${tasks.isEmpty}'),
              child: _buildBody(),
            ),
          ),
        ),
      ],
    );
  }

  // Container ສີອ່ອນຢູ່ເທິງສຸດ: ຮູບໄອຄອນ + ຈຳນວນວຽກທີ່ຍັງເຫຼືອ
  Widget _buildSummary() {
    final c = AppColors.of(context);
    final total = tasks.length;
    final done = total - remaining;
    final progress = total == 0 ? 0.0 : done / total;
    final allDone = remaining == 0 && total > 0;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: c.summaryGradient),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          // ໄອຄອນເດັ້ງເລັກນ້ອຍ ເມື່ອເຮັດຄົບທຸກວຽກ
          AnimatedScale(
            scale: allDone ? 1.12 : 1.0,
            duration: const Duration(milliseconds: 400),
            curve: Curves.elasticOut,
            child: Image.asset(
              'assets/images/todo_icon.png',
              width: 64,
              height: 64,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  transitionBuilder: (child, anim) => SlideTransition(
                    position: Tween(
                      begin: const Offset(0, 0.4),
                      end: Offset.zero,
                    ).animate(anim),
                    child: FadeTransition(opacity: anim, child: child),
                  ),
                  child: Text(
                    allDone
                        ? 'ເຮັດຄົບທຸກວຽກແລ້ວ 🎉'
                        : 'ຍັງເຫຼືອ $remaining ວຽກ',
                    key: ValueKey('$remaining|$allDone'),
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: c.heading,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'ເຮັດແລ້ວ $done ຈາກທັງໝົດ $total ວຽກ',
                  style: TextStyle(color: c.subHeading),
                ),
                const SizedBox(height: 8),
                // ແຖບຄວາມຄືບໜ້າ ເລື່ອນນຸ້ມໆ
                TweenAnimationBuilder<double>(
                  tween: Tween(end: progress),
                  duration: const Duration(milliseconds: 500),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, _) => ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: value,
                      minHeight: 8,
                      color: allDone ? Colors.green : null,
                      backgroundColor: c.card,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ຊ່ອງຄົ້ນຫາ + ປຸ່ມກັ່ນຕອງ
  Widget _buildSearchAndFilter() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
      child: Column(
        children: [
          TextField(
            controller: searchController,
            onChanged: (value) => setState(() => searchText = value),
            decoration: InputDecoration(
              hintText: 'ຄົ້ນຫາວຽກທີ່ຕ້ອງເຮັດ...',
              prefixIcon: const Icon(Icons.search),
              isDense: true,
              suffixIcon: searchText.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'ລ້າງ',
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        searchController.clear();
                        setState(() => searchText = '');
                      },
                    ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              for (final f in TaskFilter.values) ...[
                Expanded(child: _filterChip(f)),
                if (f != TaskFilter.values.last) const SizedBox(width: 8),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _filterChip(TaskFilter f) {
    final c = AppColors.of(context);
    final selected = filter == f;
    final count = switch (f) {
      TaskFilter.all => tasks.length,
      TaskFilter.pending => remaining,
      TaskFilter.done => tasks.length - remaining,
    };
    final primary = Theme.of(context).colorScheme.primary;
    final fg = selected ? (c.isDark ? Colors.black : Colors.white) : c.muted;

    return GestureDetector(
      onTap: () => setState(() => filter = f),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(vertical: 9),
        decoration: BoxDecoration(
          color: selected ? primary : c.card,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: selected ? primary : c.border),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: primary.withValues(alpha: 0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(f.icon, size: 16, color: fg),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                '${f.label} ($count)',
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: fg,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (tasks.isEmpty) {
      return _buildEmpty(
        Icons.inbox_outlined,
        'ຍັງບໍ່ມີວຽກ',
        'ກົດປຸ່ມ "ເພີ່ມວຽກ" ເພື່ອເລີ່ມຈົດວຽກ',
      );
    }
    final list = visibleTasks;
    if (list.isEmpty) {
      return _buildEmpty(
        Icons.search_off,
        'ບໍ່ພົບວຽກ',
        'ລອງປ່ຽນຄຳຄົ້ນຫາ ຫຼື ຕົວກັ່ນຕອງ',
      );
    }
    return _buildTaskList(list);
  }

  // ສະແດງເມື່ອບໍ່ມີວຽກໃຫ້ສະແດງ
  Widget _buildEmpty(IconData icon, String title, String hint) {
    final c = AppColors.of(context);
    return Center(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0.8, end: 1.0),
        duration: const Duration(milliseconds: 500),
        curve: Curves.elasticOut,
        builder: (context, s, child) => Transform.scale(scale: s, child: child),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(color: c.tint, shape: BoxShape.circle),
              child: Icon(icon, size: 64, color: c.subHeading),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: c.text,
              ),
            ),
            const SizedBox(height: 4),
            Text(hint, style: TextStyle(color: c.muted)),
          ],
        ),
      ),
    );
  }

  // ListView.builder: ສ້າງລາຍການຕາມຈຳນວນຂໍ້ມູນໃນ List
  Widget _buildTaskList(List<Task> list) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 160),
      itemCount: list.length,
      itemBuilder: (context, index) {
        final task = list[index];
        // ແຕ່ລະແຖວຄ່ອຍໆເລື່ອນຂຶ້ນມາ ຕາມລຳດັບ
        return TweenAnimationBuilder<double>(
          key: ObjectKey(task),
          tween: Tween(begin: 0, end: 1),
          duration: Duration(milliseconds: 300 + index * 60),
          curve: Curves.easeOutCubic,
          builder: (context, v, child) => Opacity(
            opacity: v,
            child: Transform.translate(
              offset: Offset(0, 20 * (1 - v)),
              child: child,
            ),
          ),
          child: _buildTaskItem(task),
        );
      },
    );
  }

  // ແຖວວຽກ 1 ອັນ: ປັດຊ້າຍເພື່ອລຶບ
  Widget _buildTaskItem(Task task) {
    final c = AppColors.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Dismissible(
        key: ObjectKey(task),
        direction: DismissDirection.endToStart,
        onDismissed: (_) => _deleteWithUndo(task),
        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 24),
          decoration: BoxDecoration(
            color: Colors.red,
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'ລຶບ',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(width: 8),
              Icon(Icons.delete_outline, color: Colors.white),
            ],
          ),
        ),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: task.isDone ? c.cardDone : c.card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: c.border),
            boxShadow: c.isDark
                ? null
                : [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: () => _openDetail(task),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // ແຖບສີດ້ານຊ້າຍ ບອກຄວາມສຳຄັນ
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      width: 5,
                      color: task.isDone
                          ? Colors.green.shade300
                          : task.priority.color,
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 10,
                          horizontal: 4,
                        ),
                        // Row: Checkbox + ຊື່ວຽກ + ກຳນົດເວລາ
                        child: Row(
                          children: [
                            Checkbox(
                              value: task.isDone,
                              activeColor: Colors.green,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(6),
                              ),
                              onChanged: (value) {
                                _update(() => task.isDone = value ?? false);
                              },
                            ),
                            Expanded(child: _taskInfo(task)),
                            Icon(Icons.chevron_right, color: c.muted),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _taskInfo(Task task) {
    final c = AppColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Hero: ຊື່ວຽກບິນໄປໜ້າລາຍລະອຽດ
        Hero(
          tag: task,
          child: Material(
            type: MaterialType.transparency,
            child: Text(
              task.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                // ເຮັດແລ້ວ = ມີເສັ້ນຂີດຂ້າມ
                decoration: task.isDone
                    ? TextDecoration.lineThrough
                    : TextDecoration.none,
                decorationColor: c.muted,
                decorationThickness: 2,
                color: task.isDone ? c.muted : c.text,
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 10,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            // ປ້າຍວຽກທີ່ຕ້ອງເຮັດ
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: c.tint,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                task.subject,
                style: TextStyle(fontSize: 12, color: c.subHeading),
              ),
            ),
            if (task.dueDate.isNotEmpty)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.event, size: 15, color: c.muted),
                  const SizedBox(width: 3),
                  Text(
                    task.dueDate,
                    style: TextStyle(fontSize: 12, color: c.muted),
                  ),
                ],
              ),
          ],
        ),
      ],
    );
  }
}
