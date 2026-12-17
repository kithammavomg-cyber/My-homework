import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart';

/// ເຮັດໃຫ້ປະຕິທິນສະແດງຊື່ມື້ ແລະ ຊື່ເດືອນແບບເຕັມ
/// ປົກກະຕິ Flutter ສະແດງແບບຫຍໍ້: "ພະຫັດ 17 ທ.ວ."
/// ໃຊ້ອັນນີ້ແທນ: "ວັນພະຫັດ 17 ທັນວາ"
class LaoDatesDelegate extends LocalizationsDelegate<MaterialLocalizations> {
  const LaoDatesDelegate();

  @override
  bool isSupported(Locale locale) => locale.languageCode == 'lo';

  @override
  Future<MaterialLocalizations> load(Locale locale) async {
    // ໂຫຼດຂໍ້ມູນວັນທີພາສາລາວຂອງ Flutter ກ່ອນ
    await GlobalMaterialLocalizations.delegate.load(locale);
    return MaterialLocalizationLo(
      fullYearFormat: DateFormat.y('lo'),
      compactDateFormat: DateFormat.yMd('lo'),
      shortDateFormat: DateFormat('d MMMM y', 'lo'),
      mediumDateFormat: DateFormat('EEEE d MMMM', 'lo'), // ຫົວຂໍ້ປະຕິທິນ
      longDateFormat: DateFormat('EEEE d MMMM y', 'lo'),
      yearMonthFormat: DateFormat.yMMMM('lo'),
      shortMonthDayFormat: DateFormat('d MMMM', 'lo'),
      decimalFormat: NumberFormat.decimalPattern('lo'),
      twoDigitZeroPaddedFormat: NumberFormat('00', 'lo'),
    );
  }

  @override
  bool shouldReload(LaoDatesDelegate old) => false;
}
