import 'package:flutter/material.dart';

/// ລະດັບຄວາມສຳຄັນຂອງວຽກ
enum Priority {
  low('ຕ່ຳ', Color(0xFF43A047), Icons.arrow_downward),
  medium('ກາງ', Color(0xFFFB8C00), Icons.remove),
  high('ສູງ', Color(0xFFE53935), Icons.priority_high);

  final String label; // ຊື່ສະແດງເປັນພາສາລາວ
  final Color color; // ສີປະຈຳລະດັບ
  final IconData icon;

  const Priority(this.label, this.color, this.icon);
}

/// ອັນທີ່ເປັນການນັດໝາຍ → ແຈ້ງເຕືອນຄົນລະແບບກັບວຽກບ້ານ
const Set<String> visitSubjects = {'ໄປໂຮງໝໍ', 'ປະຊຸມ', 'ສອບເສັງ'};

/// ລາຍການ "ວຽກທີ່ຕ້ອງເຮັດ" ໃຫ້ເລືອກ
const List<String> subjects = [
  'ໂປຣແກຣມມິງ',
  'ຄະນິດສາດ',
  'ພາສາອັງກິດ',
  'ພາສາລາວ',
  'ກິນຢາ',
  'ໄປໂຮງໝໍ',
  'ປະຊຸມ',
  'ບົດລາຍງານ',
  'ສອບເສັງ',
  'ອື່ນໆ',
];

/// ອ່ານກຳນົດສົ່ງ "15/12/2026 17:00" → DateTime (ອ່ານບໍ່ໄດ້ → null)
/// ຖ້າບໍ່ໃສ່ເວລາ ຖືວ່າສົ່ງໄດ້ຮອດທ້າຍມື້ (23:59)
DateTime? parseDue(String text) {
  final m = RegExp(r'^(\d{1,2})/(\d{1,2})/(\d{4})(?:\s+(\d{1,2}):(\d{2}))?$')
      .firstMatch(text.trim());
  if (m == null) return null;
  final d = int.parse(m[1]!), mo = int.parse(m[2]!), y = int.parse(m[3]!);
  final h = int.parse(m[4] ?? '23'), min = int.parse(m[5] ?? '59');
  if (h > 23 || min > 59) return null;
  final due = DateTime(y, mo, d, h, min);
  if (due.day != d || due.month != mo) return null; // ເຊັ່ນ 31/02
  return due;
}

/// DateTime → "15/12/2026 17:00"
String formatDue(DateTime t) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(t.day)}/${two(t.month)}/${t.year} '
      '${two(t.hour)}:${two(t.minute)}';
}

/// Class Task — ເກັບຂໍ້ມູນຂອງວຽກ 1 ອັນ
class Task {
  String title; // ຊື່ວຽກ
  String description; // ລາຍລະອຽດ
  String dueDate; // ກຳນົດສົ່ງ ເຊັ່ນ 15/12/2026 17:00 (ບໍ່ໃສ່ເວລາກໍໄດ້)
  bool isDone; // ເຮັດແລ້ວ ຫຼື ຍັງ
  String subject; // ວຽກທີ່ຕ້ອງເຮັດ ເຊັ່ນ ຄະນິດສາດ, ກິນຢາ
  Priority priority; // ຄວາມສຳຄັນ

  Task({
    required this.title,
    this.description = '',
    this.dueDate = '',
    this.isDone = false,
    this.subject = 'ອື່ນໆ',
    this.priority = Priority.medium,
  });

  /// ເປັນການນັດໝາຍບໍ (ໄປໂຮງໝໍ, ປະຊຸມ, ສອບເສັງ)
  bool get isVisit => visitSubjects.contains(subject);

  /// ປ່ຽນ Task ເປັນ Map ເພື່ອບັນທຶກລົງເຄື່ອງ (JSON)
  Map<String, dynamic> toJson() => {
    'title': title,
    'description': description,
    'dueDate': dueDate,
    'isDone': isDone,
    'subject': subject,
    'priority': priority.name,
  };

  /// ສ້າງ Task ຄືນຈາກ Map ທີ່ອ່ານມາຈາກເຄື່ອງ
  factory Task.fromJson(Map<String, dynamic> json) => Task(
    title: json['title'] as String? ?? '',
    description: json['description'] as String? ?? '',
    dueDate: json['dueDate'] as String? ?? '',
    isDone: json['isDone'] as bool? ?? false,
    subject: json['subject'] as String? ?? 'ອື່ນໆ',
    priority: Priority.values.firstWhere(
      (p) => p.name == json['priority'],
      orElse: () => Priority.medium,
    ),
  );
}
