import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../models/task.dart' show Task;

/// ແຈ້ງເຕືອນໃນໂທລະສັບ ກ່ອນຮອດກຳນົດສົ່ງວຽກ (ເຮັດວຽກໄດ້ເຖິງວ່າຈະປິດແອັບ)
/// - ມື້ກ່ອນກຳນົດ ເວລາ 08:00 → "ມື້ອື່ນຕ້ອງສົ່ງ"
/// - ມື້ກຳນົດ ເວລາ 07:00 → "ມື້ນີ້ຕ້ອງສົ່ງ"
class Reminders {
  static final _plugin = FlutterLocalNotificationsPlugin();
  static bool _ready = false;

  // ໃຊ້ໄດ້ສະເພາະ Android (ເວັບ ແລະ Windows ຂ້າມໄປ)
  static bool get _supported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'due_reminders', // id ຂອງຊ່ອງແຈ້ງເຕືອນ
      'ເຕືອນກຳນົດສົ່ງວຽກ', // ຊື່ທີ່ເຫັນໃນການຕັ້ງຄ່າໂທລະສັບ
      channelDescription: 'ເຕືອນກ່ອນຮອດມື້ສົ່ງວຽກ',
      importance: Importance.high,
      priority: Priority.high,
    ),
  );

  /// ເອີ້ນເທື່ອດຽວຕອນເປີດແອັບ: ຕັ້ງຄ່າ ແລະ ຂໍອະນຸຍາດສະແດງແຈ້ງເຕືອນ
  static Future<void> init() async {
    if (!_supported) return;
    try {
      tzdata.initializeTimeZones();
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        ),
      );
      await _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.requestNotificationsPermission();
      _ready = true;
    } catch (e) {
      debugPrint('Reminders.init: $e');
    }
  }

  /// ອ່ານວັນທີແບບ 15/12/2026 → DateTime (ຮູບແບບຜິດ → null)
  static DateTime? parseDate(String text) {
    final m = RegExp(r'^(\d{1,2})/(\d{1,2})/(\d{4})$').firstMatch(text.trim());
    if (m == null) return null;
    final d = int.parse(m[1]!), mo = int.parse(m[2]!), y = int.parse(m[3]!);
    final date = DateTime(y, mo, d);
    if (date.day != d || date.month != mo) return null; // ເຊັ່ນ 31/02
    return date;
  }

  /// ລຶບແຈ້ງເຕືອນເກົ່າທັງໝົດ ແລ້ວຕັ້ງໃໝ່ຕາມວຽກທີ່ຍັງບໍ່ແລ້ວ
  /// (ເອີ້ນທຸກເທື່ອທີ່ບັນທຶກວຽກ: ເພີ່ມ, ແກ້ໄຂ, ຕິກແລ້ວ, ລຶບ)
  static Future<void> sync(List<Task> tasks) async {
    if (!_ready) return;
    try {
      await _plugin.cancelAll();
      final now = DateTime.now();
      var id = 0;
      for (final task in tasks) {
        if (task.isDone) continue;
        final due = parseDate(task.dueDate);
        if (due == null) continue;

        final plans = [
          (
            due.subtract(const Duration(days: 1)).add(const Duration(hours: 8)),
            'ມື້ອື່ນຕ້ອງສົ່ງ: ${task.title}',
          ),
          (due.add(const Duration(hours: 7)), 'ມື້ນີ້ຕ້ອງສົ່ງ: ${task.title}'),
        ];
        for (final (time, title) in plans) {
          id++;
          if (!time.isAfter(now)) continue; // ເວລາຜ່ານໄປແລ້ວ
          await _plugin.zonedSchedule(
            id: id,
            title: title,
            body: 'ວິຊາ ${task.subject} · ກຳນົດ ${task.dueDate}',
            // ແປງເວລາຂອງເຄື່ອງເປັນ UTC ກໍພໍ (ແຈ້ງເທື່ອດຽວ ບໍ່ຊ້ຳ)
            scheduledDate: tz.TZDateTime.from(time, tz.UTC),
            notificationDetails: _details,
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          );
        }
      }
    } catch (e) {
      debugPrint('Reminders.sync: $e');
    }
  }
}
