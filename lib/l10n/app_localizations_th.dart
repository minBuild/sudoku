// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Thai (`th`).
class AppLocalizationsTh extends AppLocalizations {
  AppLocalizationsTh([String locale = 'th']) : super(locale);

  @override
  String get appTitle => 'World Sudoku';

  @override
  String get tagline => 'จดจ่ออย่างสงบ พักสมองในทุกวัน';

  @override
  String get newGame => 'เกมใหม่';

  @override
  String get records => 'สถิติ';

  @override
  String get settings => 'การตั้งค่า';

  @override
  String get continueTitle => 'เกมที่เล่นค้างไว้';

  @override
  String continueDetail(double progress, String time) {
    final intl.NumberFormat progressNumberFormat =
        intl.NumberFormat.percentPattern(localeName);
    final String progressString = progressNumberFormat.format(progress);

    return 'เสร็จ $progressString · ผ่านไป $time';
  }

  @override
  String get overwriteTitle => 'เริ่มเกมใหม่ไหม';

  @override
  String get overwriteBody => 'เกมที่เล่นค้างไว้จะหายไป';

  @override
  String get saveIncompatible =>
      'ไม่สามารถเล่นเกมที่บันทึกจากเวอร์ชันเก่าต่อได้ จึงลบออกแล้ว';

  @override
  String get cancel => 'ยกเลิก';

  @override
  String get removeAds => 'ลบโฆษณา';

  @override
  String removeAdsWithPrice(String price) {
    return 'ลบโฆษณา $price';
  }

  @override
  String get removeAdsDesc => 'ซื้อครั้งเดียว ไม่มีโฆษณาตลอดไป';

  @override
  String get removeAdsLongDesc =>
      'ลบโฆษณาทั้งหมดอย่างถาวรด้วยการซื้อครั้งเดียว แล้วจดจ่อกับปริศนาได้เต็มที่';

  @override
  String get adsRemoved => 'ลบโฆษณาแล้ว';

  @override
  String get purchasePending => 'กำลังดำเนินการ';

  @override
  String get storeUnavailable => 'เชื่อมต่อสโตร์ไม่ได้';

  @override
  String get restorePurchases => 'กู้คืนการซื้อ';

  @override
  String get restoreRequested => 'กำลังตรวจสอบประวัติการซื้อ';

  @override
  String get purchaseFailed => 'ชำระเงินไม่สำเร็จ โปรดลองอีกครั้งในภายหลัง';

  @override
  String get restoreFailed => 'กู้คืนการซื้อไม่สำเร็จ โปรดลองอีกครั้งในภายหลัง';

  @override
  String get restoreNone => 'ไม่มีการซื้อให้กู้คืน';

  @override
  String get resultRemoveAdsLine => 'อยากเล่นแบบไม่มีโฆษณาไหม';

  @override
  String get chooseDifficulty => 'เลือกระดับความยาก';

  @override
  String difficultyRule(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: 'ผิด $max ครั้งจะจบเกม · การเลิกทำไม่ลดจำนวนครั้งที่ผิด',
    );
    return '$_temp0';
  }

  @override
  String get preparing => 'กำลังจะเริ่ม';

  @override
  String get preparingSub => 'กำลังสร้างปริศนาใหม่…';

  @override
  String get puzzleFailed => 'สร้างปริศนาไม่ได้ โปรดลองอีกครั้ง';

  @override
  String get back => 'กลับ';

  @override
  String get more => 'เพิ่มเติม';

  @override
  String get restartSame => 'เริ่มใหม่';

  @override
  String get restartConfirmTitle => 'เริ่มปริศนานี้ใหม่ตั้งแต่ต้นไหม';

  @override
  String get restartConfirmBody =>
      'ตัวเลขที่กรอก เวลา และจำนวนครั้งที่ผิดจะถูกรีเซ็ต';

  @override
  String get instantCheck => 'ตรวจทันที';

  @override
  String mistakes(int count, int max) {
    return 'ผิด $count/$max';
  }

  @override
  String get undo => 'เลิกทำ';

  @override
  String get erase => 'ลบ';

  @override
  String get memo => 'โน้ต';

  @override
  String get memoOn => 'โน้ต เปิด';

  @override
  String get mistakeKept => 'การเลิกทำไม่ลดจำนวนครั้งที่ผิด';

  @override
  String cellEmpty(int row, int column) {
    return 'แถว $row คอลัมน์ $column ว่าง';
  }

  @override
  String cellValue(int row, int column, int value) {
    return 'แถว $row คอลัมน์ $column $value';
  }

  @override
  String remainingLabel(int number, int count) {
    return '$number เหลือ $count';
  }

  @override
  String get cleared => 'สำเร็จ!';

  @override
  String get gameOver => 'จบเกม';

  @override
  String clearedSub(String difficulty) {
    return 'คุณผ่านระดับ$difficultyแล้ว';
  }

  @override
  String gameOverSub(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: 'คุณผิดครบ $max ครั้งแล้ว',
    );
    return '$_temp0';
  }

  @override
  String get newBest => '🏆 สถิติใหม่';

  @override
  String get time => 'เวลา';

  @override
  String get mistakeCount => 'ผิด';

  @override
  String mistakeTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ครั้ง',
    );
    return '$_temp0';
  }

  @override
  String get difficulty => 'ระดับ';

  @override
  String get home => 'หน้าหลัก';

  @override
  String get all => 'ทั้งหมด';

  @override
  String get bestRecords => 'เวลาดีที่สุด';

  @override
  String get bestRecordsSub => 'เวลาที่เร็วที่สุดของแต่ละระดับ';

  @override
  String recentRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'สถิติล่าสุด ($count)',
    );
    return '$_temp0';
  }

  @override
  String get noRecords => 'ยังไม่มีสถิติ';

  @override
  String get noRecordsSub => 'แก้ปริศนาให้สำเร็จเพื่อดูที่นี่';

  @override
  String get clearTime => 'เวลาที่ใช้';

  @override
  String get checkOff => 'ไม่ตรวจ';

  @override
  String recordMistakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ผิด $count ครั้ง',
    );
    return '$_temp0';
  }

  @override
  String recordDate(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString';
  }

  @override
  String get clearAll => 'ลบทั้งหมด';

  @override
  String get clearAllTitle => 'ลบสถิติทั้งหมดไหม';

  @override
  String get clearAllBody => 'สถิติที่ลบแล้วจะกู้คืนไม่ได้';

  @override
  String get delete => 'ลบ';

  @override
  String get instantCheckDefault => 'ตรวจทันทีเป็นค่าเริ่มต้น';

  @override
  String get instantCheckDesc => 'แสดงคำตอบผิดทันทีที่กรอก';

  @override
  String get soundEffects => 'เอฟเฟกต์เสียง';

  @override
  String get soundEffectsDesc => 'เสียงเมื่อกรอก ผิดพลาด และแก้สำเร็จ';

  @override
  String get privacyOptions => 'ตัวเลือกความเป็นส่วนตัว';

  @override
  String get privacyOptionsDesc =>
      'ตรวจสอบหรือเปลี่ยนการตั้งค่าความยินยอมด้านโฆษณา';

  @override
  String get privacyPolicy => 'นโยบายความเป็นส่วนตัว';

  @override
  String get openLinkFailed => 'เปิดลิงก์ไม่ได้';

  @override
  String get appVersion => 'เวอร์ชันแอป';

  @override
  String get footer => 'World Sudoku';

  @override
  String get difficultyEasy => 'ง่าย';

  @override
  String get difficultyNormal => 'ปานกลาง';

  @override
  String get difficultyHard => 'ยาก';

  @override
  String get difficultyExpert => 'ผู้เชี่ยวชาญ';

  @override
  String get difficultyHell => 'นรก';

  @override
  String get hint => 'คำใบ้';

  @override
  String get hintUse => 'ใช้คำใบ้';

  @override
  String get hintRankingWarn =>
      'หากใช้คำใบ้ เกมนี้จะไม่ถูกนับในอันดับของสัปดาห์นี้';

  @override
  String get rewardHintTitle => 'ดูโฆษณาเพื่อรับคำใบ้';

  @override
  String get rewardHintBody =>
      'ดูโฆษณาสั้นๆ จนจบเพื่อรับคำใบ้ 1 ครั้ง คำใบ้ฟรีจะกลับมาเป็น 3 ครั้งในวันพรุ่งนี้';

  @override
  String get rewardContinueBody =>
      'ดูโฆษณาสั้นๆ จนจบเพื่อรีเซ็ตจำนวนครั้งที่ผิดและเล่นต่อ';

  @override
  String get watchAd => 'ดูโฆษณา';

  @override
  String get adLoading => 'กำลังโหลดโฆษณา…';

  @override
  String get adUnavailable => 'ไม่สามารถโหลดโฆษณาได้ในขณะนี้';

  @override
  String get adNotCompleted => 'ดูโฆษณาจนจบเพื่อรับรางวัล';

  @override
  String get continueAfterFail => 'เล่นต่อ';

  @override
  String get continueWithAd => 'ดูโฆษณาเพื่อเล่นต่อ';

  @override
  String get weeklyTitle => 'ความท้าทายประจำสัปดาห์';

  @override
  String weeklyWeekLabel(int week) {
    return 'สัปดาห์ที่ $week';
  }

  @override
  String weeklyEndsAt(String date) {
    return 'ถึง $date';
  }

  @override
  String get weeklyRule => 'นับอันดับเฉพาะการเล่นผ่านโดยไม่ใช้คำใบ้';

  @override
  String weeklyClearedCount(int done, int total) {
    return 'ผ่านแล้ว $done/$total';
  }

  @override
  String get weeklyChallenge => 'เล่น';

  @override
  String get weeklyRetry => 'เล่นอีกครั้ง';

  @override
  String get weeklyNotPlayed => 'ยังไม่ได้เล่น';

  @override
  String get weeklyInProgress => 'กำลังเล่น';

  @override
  String get weeklyNoLeader => 'ยังไม่มีอันดับ 1';

  @override
  String get weeklyLoadFailed => 'โหลดอันดับไม่สำเร็จ';

  @override
  String get retry => 'ลองอีกครั้ง';

  @override
  String get weeklyYouAreFirst => 'คุณคืออันดับ 1!';

  @override
  String weeklyMyBest(String time) {
    return 'สถิติดีที่สุดของฉันสัปดาห์นี้ $time';
  }

  @override
  String get weeklySending => 'กำลังส่ง — จะเสร็จสิ้นเมื่อออนไลน์';

  @override
  String get weeklyRank1 => 'อันดับ 1 สัปดาห์นี้!';

  @override
  String get weeklyHintExcluded => 'ใช้คำใบ้แล้ว — ไม่นับอันดับสัปดาห์นี้';

  @override
  String get weeklyLastWeek => 'ปริศนาของสัปดาห์ที่แล้ว — ไม่ได้บันทึก';

  @override
  String get rankingExcluded => 'ไม่นับอันดับ';

  @override
  String get anonymous => 'ไม่ระบุชื่อ';

  @override
  String get weeklyReport => 'รายงานชื่อเล่น';

  @override
  String get nickname => 'ชื่อเล่น';

  @override
  String get nicknameSet => 'ตั้งชื่อเล่น';

  @override
  String get nicknameChange => 'เปลี่ยน';

  @override
  String get nicknameHelper => 'แสดงในตารางอันดับ';

  @override
  String get nicknameTooShort => 'ใช้อย่างน้อย 2 ตัวอักษร';

  @override
  String get nicknameInvalid => 'ใช้ได้เฉพาะตัวอักษร ตัวเลข ช่องว่าง และ _';

  @override
  String get nicknameBanned => 'ไม่สามารถใช้ชื่อเล่นนี้ได้';

  @override
  String get save => 'บันทึก';

  @override
  String get worldTitle => 'ท้าทายทั่วโลก';

  @override
  String get worldCardSub => 'เลือกเมืองแล้วชิงอันดับ 1 ประจำเดือน';

  @override
  String worldChampCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'อันดับ 1 ใน $count เมือง',
    );
    return '$_temp0';
  }

  @override
  String worldMonth(String month) {
    return 'ท้าทายเดือน$month';
  }

  @override
  String get worldSearchHint => 'ค้นหาเมืองหรือประเทศ';

  @override
  String get worldSearchEmpty => 'ไม่พบเมืองที่ตรงกัน';

  @override
  String get worldMapHint => 'เลื่อนแผนที่แล้วแตะเมือง';

  @override
  String get worldLegendOpen => 'เปิดอยู่';

  @override
  String get worldLegendPlayed => 'เล่นแล้ว';

  @override
  String get worldLegendChamp => 'ฉันอันดับ 1';

  @override
  String get worldLoadFailed => 'โหลดแผนที่ไม่ได้';

  @override
  String get cityRule =>
      'แต่ละเมืองและระดับความยาก ครั้งแรกของเดือนเล่นฟรี เล่นซ้ำต้องใช้ตั๋ว';

  @override
  String get cityLoadFailed => 'โหลดสถิติอันดับ 1 ไม่ได้';

  @override
  String get cityChallenge => 'ท้าทาย!';

  @override
  String get cityRetry => 'เล่นอีกครั้ง';

  @override
  String cityRetryPrice(String price) {
    return 'เล่นอีกครั้ง $price';
  }

  @override
  String get cityUseTicket => 'ใช้ตั๋ว';

  @override
  String cityTickets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ตั๋วเล่นซ้ำ $count ใบ',
    );
    return '$_temp0';
  }

  @override
  String get cityResume => 'เล่นต่อ';

  @override
  String cityMyTime(String time) {
    return 'เวลาของฉัน $time';
  }

  @override
  String get cityMyFailed => 'ท้าทายไม่สำเร็จ';

  @override
  String get cityMyEnded => 'จบโดยไม่มีเวลา';

  @override
  String get cityOnlineRequired => 'ต้องเชื่อมต่ออินเทอร์เน็ตเพื่อท้าทาย';

  @override
  String get cityStartFailed => 'เริ่มการท้าทายไม่ได้ โปรดลองอีกครั้งภายหลัง';

  @override
  String get cityWarnTitle => 'เริ่มการท้าทาย?';

  @override
  String get cityWarnNoPause =>
      'เมื่อเริ่มแล้วหยุดพักไม่ได้ เวลาจะเดินต่อแม้ออกจากแอป';

  @override
  String cityWarnRules(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: 'ใช้คำใบ้ไม่ได้ ผิด $max ครั้งการท้าทายจะจบลง',
    );
    return '$_temp0';
  }

  @override
  String get cityWarnReady => 'เริ่มเมื่อพร้อมเล่นจนจบในรวดเดียว';

  @override
  String cityChip(String city) {
    return 'ท้าทาย $city';
  }

  @override
  String get cityLeaveTitle => 'ออกจากการท้าทาย?';

  @override
  String get cityLeaveBody =>
      'เวลายังเดินต่อ เล่นต่อได้จากเกมที่กำลังเล่นในหน้าหลัก';

  @override
  String get cityLeave => 'ออก';

  @override
  String cityResultChampion(String city) {
    return 'อันดับ 1 ของ $city เดือนนี้!';
  }

  @override
  String cityResultNotChampion(String nick, String time) {
    return 'อันดับ 1: $nick · $time';
  }

  @override
  String get citySending => 'กำลังตรวจสอบเวลา…';

  @override
  String get cityRejected => 'ตรวจสอบเวลาไม่ได้ จึงไม่ได้บันทึก';

  @override
  String get citySendFailed => 'การเชื่อมต่อขาด จึงส่งเวลาไม่ได้';

  @override
  String get cityBackToMap => 'ท้าทายเมืองอื่น';

  @override
  String get worldRandomCity => 'สุ่มเมือง';
}
