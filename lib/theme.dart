import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:shared_preferences/shared_preferences.dart';

/// ສີຫຼັກຂອງແອັບ: ສີຂຽວເຂັ້ມ (ຕົວໜັງສືຂາວອ່ານງ່າຍ)
const primaryGreen = Color(0xFF2E7D32);

/// ໂໝດສີປັດຈຸບັນ (ແຈ້ງ / ມືດ / ຕາມລະບົບ) — ທຸກໜ້າຟັງຄ່ານີ້
final themeMode = ValueNotifier<ThemeMode>(ThemeMode.system);

const _key = 'themeMode';

/// ອ່ານໂໝດສີທີ່ເຄີຍເລືອກໄວ້
Future<void> loadThemeMode() async {
  final prefs = await SharedPreferences.getInstance();
  final name = prefs.getString(_key);
  themeMode.value = ThemeMode.values.firstWhere(
    (m) => m.name == name,
    orElse: () => ThemeMode.system,
  );
}

/// ສະຫຼັບ ແຈ້ງ ↔ ມືດ ແລະ ບັນທຶກໄວ້
Future<void> toggleTheme(BuildContext context) async {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  themeMode.value = isDark ? ThemeMode.light : ThemeMode.dark;
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(_key, themeMode.value.name);
}

/// ສີທີ່ໃຊ້ຫຼາຍບ່ອນ ເລືອກຕາມໂໝດແຈ້ງ/ມືດ
class AppColors {
  final bool isDark;
  AppColors.of(BuildContext context)
    : isDark = Theme.of(context).brightness == Brightness.dark;

  Color get card => isDark ? const Color(0xFF1A261D) : Colors.white;
  Color get cardDone =>
      isDark ? const Color(0xFF1B2B22) : const Color(0xFFE6F4E1);
  Color get border =>
      isDark ? const Color(0xFF2B3D30) : const Color(0xFFDCE9DD);
  Color get heading =>
      isDark ? const Color(0xFFA5D6A7) : const Color(0xFF1B4D20);
  Color get subHeading =>
      isDark ? const Color(0xFF81C784) : const Color(0xFF2E6B33);
  Color get muted => isDark ? const Color(0xFF93A898) : const Color(0xFF66786A);
  Color get text => isDark ? const Color(0xFFE4F0E6) : Colors.black87;
  Color get tint => isDark ? const Color(0xFF1F4527) : const Color(0xFFE3F2E4);
  List<Color> get summaryGradient => isDark
      ? const [Color(0xFF1F4527), Color(0xFF15301B)]
      : const [Color(0xFFE3F2E4), Color(0xFFC5E6C8)];
}

/// ສ້າງ Theme ສຳລັບໂໝດແຈ້ງ ຫຼື ມືດ
ThemeData buildTheme(Brightness brightness) {
  final isDark = brightness == Brightness.dark;
  final scheme = ColorScheme.fromSeed(
    seedColor: primaryGreen,
    brightness: brightness,
    primary: isDark ? const Color(0xFF81C784) : primaryGreen,
  );
  final fill = isDark ? const Color(0xFF1A261D) : Colors.white;
  final border = isDark ? const Color(0xFF2B3D30) : const Color(0xFFC6D5C8);

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    fontFamily: 'Phetsarath', // ຟອນລາວ
    colorScheme: scheme,
    scaffoldBackgroundColor: isDark
        ? const Color(0xFF0E1510)
        : const Color(0xFFF5FAF5),
    appBarTheme: AppBarTheme(
      backgroundColor: isDark ? const Color(0xFF152018) : primaryGreen,
      foregroundColor: Colors.white,
      centerTitle: true,
      elevation: 0,
      titleTextStyle: const TextStyle(
        fontFamily: 'Phetsarath',
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: Colors.white,
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: isDark
          ? const Color(0xFF2E7D32)
          : const Color(0xFFC5E6C8),
      foregroundColor: isDark ? Colors.white : const Color(0xFF1B4D20),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: fill,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: border),
      ),
    ),
    // ຫົວຂໍ້ປະຕິທິນນ້ອຍລົງ ເພື່ອໃຫ້ຊື່ເດືອນເຕັມພໍດີແຖວ
    datePickerTheme: const DatePickerThemeData(
      headerHeadlineStyle: TextStyle(fontFamily: 'Phetsarath', fontSize: 24),
    ),
    // ການປ່ຽນໜ້າແບບເລື່ອນນຸ້ມນວນ ທຸກລະບົບ
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: ZoomPageTransitionsBuilder(),
        TargetPlatform.windows: ZoomPageTransitionsBuilder(),
        TargetPlatform.linux: ZoomPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
      },
    ),
  );
}
