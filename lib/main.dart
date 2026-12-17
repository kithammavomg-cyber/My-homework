import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'lao_dates.dart';
import 'screens/home_screen.dart';
import 'services/reminders.dart';
import 'theme.dart';

// ຈຸດເລີ່ມຕົ້ນຂອງແອັບ
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await loadThemeMode(); // ອ່ານໂໝດແຈ້ງ/ມືດ ທີ່ເຄີຍເລືອກ
  await Reminders.init(); // ຕັ້ງຄ່າແຈ້ງເຕືອນ ແລະ ຂໍອະນຸຍາດ
  runApp(const TodoApp());
}

class TodoApp extends StatelessWidget {
  const TodoApp({super.key});

  @override
  Widget build(BuildContext context) {
    // ValueListenableBuilder: ປ່ຽນ Theme ທັນທີເມື່ອກົດປຸ່ມແຈ້ງ/ມືດ
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeMode,
      builder: (context, mode, _) => MaterialApp(
        title: 'My homework',
        debugShowCheckedModeBanner: false,

        // ຕັ້ງພາສາລາວ (ໃຫ້ປະຕິທິນ ແລະ ປຸ່ມຕ່າງໆເປັນພາສາລາວ)
        locale: const Locale('lo'),
        supportedLocales: const [Locale('lo'), Locale('en')],
        localizationsDelegates: const [
          LaoDatesDelegate(), // ຊື່ເດືອນແບບເຕັມ (ຕ້ອງຢູ່ກ່ອນ)
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],

        theme: buildTheme(Brightness.light),
        darkTheme: buildTheme(Brightness.dark),
        themeMode: mode,
        home: const HomeScreen(),
      ),
    );
  }
}
