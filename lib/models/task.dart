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

/// ລາຍຊື່ວິຊາໃຫ້ເລືອກ
const List<String> subjects = [
  'ໂປຣແກຣມມິງ',
  'ຄະນິດສາດ',
  'ພາສາອັງກິດ',
  'ພາສາລາວ',
  'ຟີຊິກ',
  'ອື່ນໆ',
];

/// Class Task — ເກັບຂໍ້ມູນຂອງວຽກ 1 ອັນ
class Task {
  String title; // ຊື່ວຽກ
  String description; // ລາຍລະອຽດ
  String dueDate; // ກຳນົດສົ່ງ ເຊັ່ນ 15/12/2026
  bool isDone; // ເຮັດແລ້ວ ຫຼື ຍັງ
  String subject; // ວິຊາ
  Priority priority; // ຄວາມສຳຄັນ

  Task({
    required this.title,
    this.description = '',
    this.dueDate = '',
    this.isDone = false,
    this.subject = 'ອື່ນໆ',
    this.priority = Priority.medium,
  });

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
