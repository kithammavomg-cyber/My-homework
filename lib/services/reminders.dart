import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../models/task.dart' show Task, parseDue;

/// ແຈ້ງເຕືອນໃນໂທລະສັບ (ເຮັດວຽກໄດ້ເຖິງວ່າຈະປິດແອັບ) ມີ 3 ແບບ:
/// - ວຽກບ້ານ: ມື້ກ່ອນ 08:00, ມື້ກຳນົດ 07:00, ກ່ອນໝົດເວລາ 1 ຊົ່ວໂມງ, ຮອດເວລາ
/// - ນັດໝາຍ (ໄປໂຮງໝໍ, ປະຊຸມ, ສອບເສັງ): ແລງກ່ອນ 18:00, ກ່ອນ 1 ຊົ່ວໂມງ, ຮອດເວລານັດ
/// - ໃກ້ເວລາ (ເຫຼືອບໍ່ເກີນ 1 ຊົ່ວໂມງ): ທັນທີທີ່ບັນທຶກ, ກ່ອນ 10 ນາທີ, ຮອດເວລາ
class Reminders {
  static final _plugin = FlutterLocalNotificationsPlugin();
  static bool _ready = false;

  // ໃຊ້ໄດ້ສະເພາະ Android (ເວັບ ແລະ Windows ຂ້າມໄປ)
  static bool get _supported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  static AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'due_reminders', // id ຂອງຊ່ອງແຈ້ງເຕືອນ
      'ເຕືອນກຳນົດເວລາຂອງວຽກ', // ຊື່ທີ່ເຫັນໃນການຕັ້ງຄ່າໂທລະສັບ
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
      await _android?.requestNotificationsPermission();
      _ready = true;
    } catch (e) {
      debugPrint('Reminders.init: $e');
    }
  }

  /// ຄວນຖາມສິດ "ໂມງປຸກ ແລະ ການເຕືອນ" ບໍ (ຖາມເທື່ອດຽວ)
  /// Android 14 ຂຶ້ນໄປ ຕ້ອງອະນຸຍາດກ່ອນ ຈຶ່ງຈະເຕືອນກົງນາທີ
  static Future<bool> shouldAskExact() async {
    if (!_ready || await _canBeExact()) return false;
    const key = 'askedExactAlarm';
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(key) ?? false) return false;
    await prefs.setBool(key, true);
    return true;
  }

  /// ເປີດໜ້າຕັ້ງຄ່າໂທລະສັບ ໃຫ້ຜູ້ໃຊ້ອະນຸຍາດ
  static Future<void> requestExact() async {
    try {
      await _android?.requestExactAlarmsPermission();
    } catch (e) {
      debugPrint('Reminders.requestExact: $e');
    }
  }

  static Future<bool> _canBeExact() async {
    try {
      return await _android?.canScheduleExactNotifications() ?? false;
    } catch (_) {
      return false;
    }
  }

  /// ເຫຼືອຈັກນາທີ ຖ້າໃກ້ເວລາແລ້ວ (ບໍ່ເກີນ 60 ນາທີ); ຖ້າຍັງບໍ່ໃກ້ → null
  static int? urgentMinutes(Task task, {DateTime? now}) {
    final due = parseDue(task.dueDate);
    if (task.isDone || due == null || !task.dueDate.contains(':')) return null;
    final left = due.difference(now ?? DateTime.now());
    if (left <= Duration.zero || left > const Duration(hours: 1)) return null;
    return (left.inSeconds / 60).ceil();
  }

  /// ເວລາ ແລະ ຂໍ້ຄວາມແຈ້ງເຕືອນທີ່ຍັງຈະມາຮອດ ຂອງວຽກ 1 ອັນ
  /// (ວຽກທີ່ເຮັດແລ້ວ ຫຼື ບໍ່ມີກຳນົດ → ບໍ່ເຕືອນ)
  static List<(DateTime, String)> plansFor(Task task, {DateTime? now}) {
    final due = parseDue(task.dueDate);
    if (task.isDone || due == null) return [];
    final from = now ?? DateTime.now();
    final isVisit = task.isVisit;
    final hasTime = task.dueDate.contains(':');
    final hourBefore = due.subtract(const Duration(hours: 1));
    // ມື້ກ່ອນກຳນົດ / ມື້ກຳນົດ ຕາມໂມງທີ່ຕ້ອງການ
    DateTime dayBefore(int hour) =>
        DateTime(due.year, due.month, due.day - 1, hour);
    final morning = DateTime(due.year, due.month, due.day, 7);

    final List<(DateTime, String)> plans;
    if (urgentMinutes(task, now: from) != null) {
      plans = [
        (
          due.subtract(const Duration(minutes: 10)),
          isVisit ? 'ອີກ 10 ນາທີມີນັດ' : 'ອີກ 10 ນາທີໝົດເວລາ',
        ),
        (due, isVisit ? 'ຮອດເວລານັດແລ້ວ' : 'ຮອດເວລາແລ້ວ'),
      ];
    } else if (isVisit && hasTime) {
      final clock = task.dueDate.trim().split(' ').last;
      plans = [
        (dayBefore(18), 'ມື້ອື່ນມີນັດ $clock'),
        (hourBefore, 'ອີກ 1 ຊົ່ວໂມງມີນັດ'),
        (due, 'ຮອດເວລານັດແລ້ວ'),
      ];
    } else if (isVisit) {
      plans = [(dayBefore(18), 'ມື້ອື່ນມີນັດ'), (morning, 'ມື້ນີ້ມີນັດ')];
    } else {
      plans = [
        (dayBefore(8), 'ມື້ອື່ນຕ້ອງສົ່ງ'),
        // ຖ້າສົ່ງກ່ອນ 09:00 ເຕືອນ 07:00 ຈະຊ້ຳກັບເທື່ອທີ 3 → ເຕືອນແລງກ່ອນແທນ
        if (due.hour >= 9)
          (morning, 'ມື້ນີ້ຕ້ອງສົ່ງ')
        else
          (dayBefore(20), 'ມື້ອື່ນເຊົ້າຕ້ອງສົ່ງ'),
        (hourBefore, 'ໃກ້ໝົດເວລາ ອີກ 1 ຊົ່ວໂມງ'),
        // ບໍ່ໄດ້ໃສ່ເວລາ = 23:59 → ບໍ່ຕ້ອງເຕືອນຕອນທ່ຽງຄືນ
        if (hasTime) (due, 'ຮອດເວລາແລ້ວ'),
      ];
    }
    return plans.where((p) => p.$1.isAfter(from)).toList();
  }

  static String _body(Task task) => task.isVisit
      ? '${task.subject} · ນັດ ${task.dueDate}'
      : '${task.subject} · ກຳນົດ ${task.dueDate}';

  /// ເຕືອນທັນທີຫຼັງບັນທຶກ ຖ້າໃກ້ເວລາແລ້ວ
  static Future<void> notifyIfUrgent(Task task) async {
    final minutes = urgentMinutes(task);
    if (!_ready || minutes == null) return;
    final what = task.isVisit ? 'ມີນັດ' : 'ໝົດເວລາ';
    try {
      await _plugin.show(
        id: 0,
        title: 'ອີກ $minutes ນາທີ$what: ${task.title}',
        body: _body(task),
        notificationDetails: _details,
      );
    } catch (e) {
      debugPrint('Reminders.notifyIfUrgent: $e');
    }
  }

  static Future<void> _queue = Future.value();

  /// ລຶບແຈ້ງເຕືອນເກົ່າທັງໝົດ ແລ້ວຕັ້ງໃໝ່ຕາມວຽກທີ່ຍັງບໍ່ແລ້ວ
  /// (ເອີ້ນທຸກເທື່ອທີ່ບັນທຶກວຽກ: ເພີ່ມ, ແກ້ໄຂ, ຕິກແລ້ວ, ລຶບ)
  /// ເຮັດເທື່ອລະອັນຕາມຄິວ ເພື່ອບໍ່ໃຫ້ການຕັ້ງ 2 ເທື່ອປົນກັນ
  static Future<void> sync(List<Task> tasks) {
    if (!_ready) return Future.value();
    final copy = List.of(tasks);
    return _queue = _queue.then((_) => _scheduleAll(copy));
  }

  static Future<void> _scheduleAll(List<Task> tasks) async {
    try {
      await _plugin.cancelAll();
      final mode = await _canBeExact()
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.inexactAllowWhileIdle;
      var id = 0;
      for (final task in tasks) {
        for (final (time, label) in plansFor(task)) {
          id++;
          await _plugin.zonedSchedule(
            id: id,
            title: '$label: ${task.title}',
            body: _body(task),
            // ແປງເວລາຂອງເຄື່ອງເປັນ UTC ກໍພໍ (ແຈ້ງເທື່ອດຽວ ບໍ່ຊ້ຳ)
            scheduledDate: tz.TZDateTime.from(time, tz.UTC),
            notificationDetails: _details,
            androidScheduleMode: mode,
          );
        }
      }
    } catch (e) {
      debugPrint('Reminders.sync: $e');
    }
  }
}
