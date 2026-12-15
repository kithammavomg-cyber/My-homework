import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:todo_app/main.dart';
import 'package:todo_app/models/task.dart';
import 'package:todo_app/screens/stats_screen.dart';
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

    // ປ້ອນຊື່, ເລືອກວິຊາ ແລະ ຄວາມສຳຄັນສູງ ແລ້ວບັນທຶກ
    await tester.enterText(find.byType(TextField).first, 'ວຽກທົດສອບ');
    await tester.tap(find.text('ຟີຊິກ'));
    await tester.tap(find.text('ສູງ'));
    await tester.ensureVisible(find.text('ບັນທຶກ'));
    await tester.tap(find.text('ບັນທຶກ'));
    await tester.pumpAndSettle();
    expect(find.text('ຍັງເຫຼືອ 3 ວຽກ'), findsOneWidget);
    expect(find.text('ຟີຊິກ'), findsOneWidget);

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

  test('parseDate ອ່ານ dd/MM/yyyy', () {
    expect(StatsView.parseDate('15/12/2026'), DateTime(2026, 12, 15));
    expect(StatsView.parseDate('2026-12-15'), isNull);
    expect(StatsView.parseDate('40/13/2026'), isNull);
  });
}
