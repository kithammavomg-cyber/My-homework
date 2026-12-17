import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:todo_app/main.dart';
import 'package:todo_app/models/task.dart';
import 'package:todo_app/screens/stats_screen.dart';
import 'package:todo_app/services/reminders.dart';
import 'package:todo_app/services/task_storage.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('ເພີ່ມ, ກວດຂໍ້ມູນ, ແກ້ໄຂ ແລະ ລຶບວຽກ', (tester) async {
    await tester.pumpWidget(const TodoApp());
    await tester.pumpAndSettle();

    expect(find.text('ວຽກຂອງຂ້ອຍ'), findsOneWidget);
    expect(find.text('ຍັງເຫຼືອ 2 ວຽກ'), findsOneWidget);

    // ບັນທຶກໂດຍບໍ່ປ້ອນຊື່ → ມີຂໍ້ຄວາມເຕືອນ
    await tester.tap(find.text('ເພີ່ມວຽກ'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('ບັນທຶກ'));
    await tester.tap(find.text('ບັນທຶກ'));
    await tester.pump();
    expect(find.text('ກະລຸນາປ້ອນຊື່ວຽກ'), findsOneWidget);

    // ປ້ອນຊື່, ເລືອກວຽກທີ່ຕ້ອງເຮັດ ແລະ ຄວາມສຳຄັນສູງ ແລ້ວບັນທຶກ
    await tester.enterText(find.byType(TextField).first, 'ວຽກທົດສອບ');
    await tester.tap(find.text('ກິນຢາ'));
    await tester.tap(find.text('ສູງ'));
    await tester.ensureVisible(find.text('ບັນທຶກ'));
    await tester.tap(find.text('ບັນທຶກ'));
    await tester.pumpAndSettle();
    expect(find.text('ຍັງເຫຼືອ 3 ວຽກ'), findsOneWidget);
    expect(find.text('ກິນຢາ'), findsOneWidget);

    // ບັນທຶກລົງເຄື່ອງແລ້ວ
    final saved = await TaskStorage.load();
    expect(saved!.first.title, 'ວຽກທົດສອບ');
    expect(saved.first.priority, Priority.high);

    // ເຂົ້າໜ້າລາຍລະອຽດ → ແກ້ໄຂຊື່
    ScaffoldMessenger.of(tester.element(find.byType(Scaffold).first))
        .hideCurrentSnackBar();
    await tester.pumpAndSettle();
    await tester.tap(find.text('ວຽກທົດສອບ'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('ແກ້ໄຂວຽກ'));
    await tester.pumpAndSettle();
    expect(find.text('ແກ້ໄຂວຽກ'), findsWidgets);
    await tester.enterText(find.byType(TextField).first, 'ວຽກແກ້ໄຂແລ້ວ');
    await tester.ensureVisible(find.text('ບັນທຶກ'));
    await tester.tap(find.text('ບັນທຶກ'));
    await tester.pumpAndSettle();
    expect(find.text('ວຽກແກ້ໄຂແລ້ວ'), findsOneWidget);

    // ລຶບວຽກ
    await tester.tap(find.text('ລຶບວຽກ'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ລຶບ'));
    await tester.pumpAndSettle();
    expect(find.text('ລາຍລະອຽດວຽກ'), findsNothing);
    expect(find.byType(Checkbox), findsNWidgets(3));
    expect((await TaskStorage.load())!.length, 3);
  });

  testWidgets('ຄົ້ນຫາ ແລະ ກັ່ນຕອງ', (tester) async {
    await tester.pumpWidget(const TodoApp());
    await tester.pumpAndSettle();

    // ກັ່ນຕອງ: ເຮັດແລ້ວ → ເຫຼືອ 1 ວຽກ
    await tester.tap(find.text('ເຮັດແລ້ວ (1)'));
    await tester.pumpAndSettle();
    expect(find.byType(Checkbox), findsOneWidget);

    // ກັ່ນຕອງ: ທັງໝົດ + ຄົ້ນຫາ "ຄະນິດ"
    await tester.tap(find.text('ທັງໝົດ (3)'));
    await tester.enterText(find.byType(TextField).first, 'ຄະນິດ');
    await tester.pumpAndSettle();
    expect(find.byType(Checkbox), findsOneWidget);
    expect(find.text('ເຮັດແບບຝຶກຫັດຄະນິດສາດ'), findsOneWidget);

    // ບໍ່ພົບ
    await tester.enterText(find.byType(TextField).first, 'xyz');
    await tester.pumpAndSettle();
    expect(find.text('ບໍ່ພົບວຽກ'), findsOneWidget);
  });

  testWidgets('ປຸ່ມ ເບິ່ງສະຖິຕິ ລຸ່ມຈໍ: ເປີດໜ້າສະຖິຕິ ແລະ ກັບຄືນ', (
    tester,
  ) async {
    await tester.pumpWidget(const TodoApp());
    await tester.pumpAndSettle();

    // ກົດປຸ່ມ "ເບິ່ງສະຖິຕິ" ທີ່ລຸ່ມຈໍ
    await tester.tap(find.text('ເບິ່ງສະຖິຕິ'));
    await tester.pumpAndSettle();
    expect(find.text('ສະຖິຕິ'), findsOneWidget);

    expect(find.text('33%'), findsOneWidget);
    expect(find.text('ເຮັດແລ້ວ 1 ຈາກ 3 ວຽກ'), findsOneWidget);
    expect(find.text('ໂປຣແກຣມມິງ'), findsOneWidget);
    expect(find.text('0/1'), findsNWidgets(2)); // ໂປຣແກຣມມິງ, ຄະນິດສາດ
    expect(find.text('1/1'), findsOneWidget); // ພາສາອັງກິດ

    // ກັບຄືນໜ້າຫຼັກ
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('ຍັງເຫຼືອ 2 ວຽກ'), findsOneWidget);
  });

  testWidgets('ສະຖິຕິ: ນັບວຽກເລີຍກຳນົດ ແລະ ຕາມຄວາມສຳຄັນ', (tester) async {
    final tasks = [
      Task(title: 'a', dueDate: '01/12/2026', priority: Priority.high),
      Task(title: 'b', dueDate: '20/12/2026', priority: Priority.high),
      Task(title: 'c', dueDate: '01/12/2026', isDone: true),
      Task(title: 'd', dueDate: 'ບໍ່ຮູ້', priority: Priority.low),
    ];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatsView(tasks: tasks, today: DateTime(2026, 12, 9)),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('25%'), findsOneWidget);
    expect(find.text('2 ວຽກ'), findsOneWidget); // ສູງ
    expect(find.text('1 ວຽກ'), findsOneWidget); // ຕ່ຳ
    expect(find.text('0 ວຽກ'), findsOneWidget); // ກາງ
    // ຍັງບໍ່ແລ້ວ 3, ເລີຍກຳນົດ 1 (ວຽກ a ເທົ່ານັ້ນ)
    expect(find.text('3'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
  });

  test('parseDue ອ່ານວັນທີ ແລະ ເວລາ', () {
    expect(parseDue('15/12/2026 17:05'), DateTime(2026, 12, 15, 17, 5));
    // ວຽກເກົ່າທີ່ບໍ່ມີເວລາ → ທ້າຍມື້
    expect(parseDue('15/12/2026'), DateTime(2026, 12, 15, 23, 59));
    expect(parseDue('2026-12-15'), isNull);
    expect(parseDue('31/02/2026 10:00'), isNull);
    expect(parseDue('15/12/2026 24:00'), isNull);
    expect(formatDue(DateTime(2026, 1, 5, 9, 3)), '05/01/2026 09:03');
  });

  test('ແຈ້ງເຕືອນວຽກບ້ານ 4 ເທື່ອ', () {
    final now = DateTime(2026, 12, 20);
    final task = Task(title: 'ກ', dueDate: '01/01/2027 17:00');
    expect(Reminders.plansFor(task, now: now), [
      (DateTime(2026, 12, 31, 8), 'ມື້ອື່ນຕ້ອງສົ່ງ'),
      (DateTime(2027, 1, 1, 7), 'ມື້ນີ້ຕ້ອງສົ່ງ'),
      (DateTime(2027, 1, 1, 16), 'ໃກ້ໝົດເວລາ ອີກ 1 ຊົ່ວໂມງ'),
      (DateTime(2027, 1, 1, 17), 'ຮອດເວລາແລ້ວ'),
    ]);
    // ເວລາທີ່ຜ່ານໄປແລ້ວ ບໍ່ນັບ
    expect(
      Reminders.plansFor(task, now: DateTime(2027, 1, 1, 9)),
      hasLength(2),
    );

    // ກຳນົດເວລາເຊົ້າ → ເທື່ອທີ 2 ເຕືອນແລງກ່ອນ
    task.dueDate = '01/01/2027 06:30';
    expect(Reminders.plansFor(task, now: now).map((p) => p.$1), [
      DateTime(2026, 12, 31, 8),
      DateTime(2026, 12, 31, 20),
      DateTime(2027, 1, 1, 5, 30),
      DateTime(2027, 1, 1, 6, 30),
    ]);

    // ບໍ່ໄດ້ໃສ່ເວລາ → ບໍ່ເຕືອນຕອນ 23:59
    task.dueDate = '01/01/2027';
    expect(
      Reminders.plansFor(task, now: now).last.$1,
      DateTime(2027, 1, 1, 22, 59),
    );

    // ເຮັດແລ້ວ ຫຼື ບໍ່ມີກຳນົດ → ບໍ່ເຕືອນ
    task.isDone = true;
    expect(Reminders.plansFor(task, now: now), isEmpty);
    expect(Reminders.plansFor(Task(title: 'ຂ'), now: now), isEmpty);
  });

  test('ແຈ້ງເຕືອນນັດໝໍ', () {
    final now = DateTime(2026, 12, 17, 14);
    final task = Task(
      title: 'ໄປຫາໝໍ',
      subject: 'ໄປໂຮງໝໍ',
      dueDate: '18/12/2026 09:00',
    );
    expect(Reminders.plansFor(task, now: now), [
      (DateTime(2026, 12, 17, 18), 'ມື້ອື່ນມີນັດ 09:00'),
      (DateTime(2026, 12, 18, 8), 'ອີກ 1 ຊົ່ວໂມງມີນັດ'),
      (DateTime(2026, 12, 18, 9), 'ຮອດເວລານັດແລ້ວ'),
    ]);
    // ປະຊຸມ ແລະ ສອບເສັງ ເຕືອນແບບນັດໝາຍ, ບົດລາຍງານ ເຕືອນແບບວຽກບ້ານ
    for (final (subject, isVisit) in [
      ('ປະຊຸມ', true),
      ('ສອບເສັງ', true),
      ('ບົດລາຍງານ', false),
    ]) {
      expect(subjects, contains(subject));
      final t = Task(title: 'ກ', subject: subject, dueDate: task.dueDate);
      expect(
        Reminders.plansFor(t, now: now).last.$2,
        isVisit ? 'ຮອດເວລານັດແລ້ວ' : 'ຮອດເວລາແລ້ວ',
      );
    }
    task.dueDate = '18/12/2026'; // ບໍ່ຮູ້ເວລານັດ
    expect(Reminders.plansFor(task, now: now), [
      (DateTime(2026, 12, 17, 18), 'ມື້ອື່ນມີນັດ'),
      (DateTime(2026, 12, 18, 7), 'ມື້ນີ້ມີນັດ'),
    ]);
  });

  test('ແຈ້ງເຕືອນເມື່ອໃກ້ເວລາ', () {
    final now = DateTime(2026, 12, 17, 14);
    final task = Task(
      title: 'ໄປຫາໝໍ',
      subject: 'ໄປໂຮງໝໍ',
      dueDate: '17/12/2026 14:30',
    );
    expect(Reminders.urgentMinutes(task, now: now), 30);
    expect(Reminders.plansFor(task, now: now), [
      (DateTime(2026, 12, 17, 14, 20), 'ອີກ 10 ນາທີມີນັດ'),
      (DateTime(2026, 12, 17, 14, 30), 'ຮອດເວລານັດແລ້ວ'),
    ]);
    // ວຽກທົ່ວໄປ ກໍເຕືອນຕອນຮອດເວລາຄືກັນ
    final pill = Task(
      title: 'ກິນຢາ',
      subject: 'ກິນຢາ',
      dueDate: '17/12/2026 14:30',
    );
    expect(Reminders.plansFor(pill, now: now), [
      (DateTime(2026, 12, 17, 14, 20), 'ອີກ 10 ນາທີໝົດເວລາ'),
      (DateTime(2026, 12, 17, 14, 30), 'ຮອດເວລາແລ້ວ'),
    ]);
    // ເຫຼືອ 5 ນາທີ → ເຫຼືອແຕ່ຕອນຮອດເວລາ
    task.dueDate = '17/12/2026 14:05';
    expect(Reminders.plansFor(task, now: now), hasLength(1));
    // 60 ນາທີນັບວ່າໃກ້ເວລາ, 61 ນາທີ ຫຼື ກາຍແລ້ວ ບໍ່ນັບ
    task.dueDate = '17/12/2026 15:00';
    expect(Reminders.urgentMinutes(task, now: now), 60);
    task.dueDate = '17/12/2026 15:01';
    expect(Reminders.urgentMinutes(task, now: now), isNull);
    task.dueDate = '17/12/2026 13:59';
    expect(Reminders.urgentMinutes(task, now: now), isNull);
  });

  testWidgets('ເລືອກວັນທີ ແລະ ເວລາ ຄົນລະຊ່ອງ', (tester) async {
    await tester.pumpWidget(const TodoApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('ເພີ່ມວຽກ'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'ມີເວລາ');
    await tester.pumpAndSettle();
    final ok = MaterialLocalizations.of(
      tester.element(find.byType(TextField).first),
    ).okButtonLabel;

    Future<void> tapOn(Finder f) async {
      await tester.ensureVisible(f);
      await tester.pumpAndSettle();
      await tester.tap(f);
      await tester.pumpAndSettle();
    }

    // ເລືອກແຕ່ເວລາ → ບໍ່ບັນທຶກ
    await tapOn(find.byIcon(Icons.access_time));
    await tapOn(find.text(ok));
    expect(find.text('17:00'), findsOneWidget);
    await tapOn(find.text('ບັນທຶກ'));
    expect(find.text('ກະລຸນາເລືອກວັນທີນຳ'), findsOneWidget);

    // ເລືອກວັນທີນຳ → ບັນທຶກໄດ້
    await tapOn(find.byIcon(Icons.calendar_today));
    await tapOn(find.text(ok));
    await tapOn(find.text('ບັນທຶກ'));

    final now = DateTime.now();
    var saved = (await TaskStorage.load())!.first;
    expect(saved.title, 'ມີເວລາ');
    expect(
      saved.dueDate,
      formatDue(DateTime(now.year, now.month, now.day, 17)),
    );

    // ແກ້ໄຂ: ຂໍ້ມູນເກົ່າຢູ່ໃນ 2 ຊ່ອງ, ເອົາເວລາອອກໄດ້
    // (ເຊື່ອງ SnackBar ກ່ອນ ເພາະມັນບັງປຸ່ມບັນທຶກ)
    ScaffoldMessenger.of(tester.element(find.byType(Scaffold).first))
        .hideCurrentSnackBar();
    await tester.pumpAndSettle();
    await tapOn(find.text('ມີເວລາ'));
    await tapOn(find.byTooltip('ແກ້ໄຂວຽກ'));
    expect(find.text('17:00'), findsOneWidget);
    await tapOn(find.text('ບໍ່ໃສ່ເວລາ'));
    await tapOn(find.text('ບັນທຶກ'));
    await tapOn(find.byType(BackButton));
    saved = (await TaskStorage.load())!.first;
    expect(
      saved.dueDate,
      formatDue(DateTime(now.year, now.month, now.day)).split(' ').first,
    );
  });

  testWidgets('ປະຕິທິນສະແດງຊື່ເດືອນເຕັມ ຄົບ 12 ເດືອນ', (tester) async {
    await tester.pumpWidget(const TodoApp());
    await tester.pumpAndSettle();
    final l = MaterialLocalizations.of(tester.element(find.byType(Scaffold)));
    const months = [
      'ມັງກອນ', 'ກຸມພາ', 'ມີນາ', 'ເມສາ', 'ພຶດສະພາ', 'ມິຖຸນາ', //
      'ກໍລະກົດ', 'ສິງຫາ', 'ກັນຍາ', 'ຕຸລາ', 'ພະຈິກ', 'ທັນວາ',
    ];
    for (var m = 1; m <= 12; m++) {
      final d = DateTime(2026, m, 17);
      expect(l.formatMediumDate(d), endsWith('17 ${months[m - 1]}'));
      expect(l.formatMonthYear(d), contains(months[m - 1]));
    }
    expect(l.formatMediumDate(DateTime(2026, 12, 17)), 'ວັນພະຫັດ 17 ທັນວາ');
  });
}
