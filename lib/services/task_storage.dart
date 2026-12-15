import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/task.dart';
import 'reminders.dart';

/// ບັນທຶກ ແລະ ອ່ານລາຍການວຽກ ລົງໃນເຄື່ອງ (shared_preferences)
/// ເຮັດໃຫ້ປິດແອັບແລ້ວເປີດໃໝ່ ວຽກຍັງຢູ່ຄືເກົ່າ
class TaskStorage {
  static const _key = 'tasks';

  /// ອ່ານວຽກ; ຄືນ null ຖ້າຍັງບໍ່ເຄີຍບັນທຶກ (ເປີດແອັບເທື່ອທຳອິດ)
  static Future<List<Task>?> load() async {
    final prefs = await SharedPreferences.getInstance();
    final text = prefs.getString(_key);
    if (text == null) return null;
    try {
      final list = jsonDecode(text) as List;
      return list
          .map((e) => Task.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (_) {
      return null; // ຂໍ້ມູນເສຍຫາຍ → ເລີ່ມໃໝ່
    }
  }

  /// ບັນທຶກວຽກທັງໝົດ ເປັນຂໍ້ຄວາມ JSON
  static Future<void> save(List<Task> tasks) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode(tasks.map((t) => t.toJson()).toList()),
    );
    await Reminders.sync(tasks); // ຕັ້ງແຈ້ງເຕືອນໃໝ່ຕາມວຽກລ່າສຸດ
  }
}
