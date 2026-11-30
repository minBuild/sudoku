// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'World Sudoku';

  @override
  String get tagline => 'تركيز هادئ واستراحة يومية لعقلك';

  @override
  String get newGame => 'لعبة جديدة';

  @override
  String get records => 'السجلات';

  @override
  String get settings => 'الإعدادات';

  @override
  String get continueTitle => 'لعبة قيد التقدم';

  @override
  String continueDetail(double progress, String time) {
    final intl.NumberFormat progressNumberFormat =
        intl.NumberFormat.percentPattern(localeName);
    final String progressString = progressNumberFormat.format(progress);

    return 'اكتمل $progressString · مضى $time';
  }

  @override
  String get overwriteTitle => 'هل تريد بدء لعبة جديدة؟';

  @override
  String get overwriteBody => 'ستفقد اللعبة الجارية.';

  @override
  String get saveIncompatible =>
      'تعذّر استئناف لعبة محفوظة من إصدار أقدم، لذا تم حذفها.';

  @override
  String get cancel => 'إلغاء';

  @override
  String get removeAds => 'إزالة الإعلانات';

  @override
  String removeAdsWithPrice(String price) {
    return 'إزالة الإعلانات $price';
  }

  @override
  String get removeAdsDesc => 'شراء واحد، بلا إعلانات إلى الأبد';

  @override
  String get removeAdsLongDesc =>
      'أزل جميع الإعلانات نهائيًا بعملية شراء واحدة وركّز تمامًا على اللغز.';

  @override
  String get adsRemoved => 'تمت إزالة الإعلانات';

  @override
  String get purchasePending => 'جارٍ المعالجة';

  @override
  String get storeUnavailable => 'تعذّر الاتصال بالمتجر';

  @override
  String get restorePurchases => 'استعادة المشتريات';

  @override
  String get restoreRequested => 'جارٍ التحقق من سجل مشترياتك';

  @override
  String get purchaseFailed => 'تعذّر إتمام الدفع. يُرجى المحاولة لاحقًا';

  @override
  String get restoreFailed => 'تعذّرت استعادة المشتريات. يُرجى المحاولة لاحقًا';

  @override
  String get restoreNone => 'لا توجد مشتريات لاستعادتها';

  @override
  String get resultRemoveAdsLine => 'هل تريد اللعب بلا إعلانات؟';

  @override
  String get chooseDifficulty => 'اختر مستوى الصعوبة';

  @override
  String difficultyRule(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: 'تنتهي اللعبة بعد $max خطأ · التراجع لا يقلل الأخطاء',
      many: 'تنتهي اللعبة بعد $max خطأً · التراجع لا يقلل الأخطاء',
      few: 'تنتهي اللعبة بعد $max أخطاء · التراجع لا يقلل الأخطاء',
      two: 'تنتهي اللعبة بعد $max خطأين · التراجع لا يقلل الأخطاء',
      one: 'تنتهي اللعبة بعد $max خطأ · التراجع لا يقلل الأخطاء',
      zero: 'تنتهي اللعبة بعد $max خطأ · التراجع لا يقلل الأخطاء',
    );
    return '$_temp0';
  }

  @override
  String get preparing => 'سنبدأ بعد قليل';

  @override
  String get preparingSub => 'جارٍ إنشاء لغز جديد…';

  @override
  String get puzzleFailed => 'تعذّر إنشاء اللغز. يُرجى المحاولة مرة أخرى';

  @override
  String get back => 'رجوع';

  @override
  String get more => 'المزيد';

  @override
  String get restartSame => 'إعادة اللغز';

  @override
  String get restartConfirmTitle => 'هل تريد إعادة هذا اللغز من البداية؟';

  @override
  String get restartConfirmBody =>
      'ستتم إعادة تعيين الأرقام المُدخلة والوقت والأخطاء.';

  @override
  String get instantCheck => 'التحقق الفوري';

  @override
  String mistakes(int count, int max) {
    return 'الأخطاء $count/$max';
  }

  @override
  String get undo => 'تراجع';

  @override
  String get erase => 'مسح';

  @override
  String get memo => 'ملاحظات';

  @override
  String get memoOn => 'ملاحظات مفعّلة';

  @override
  String get mistakeKept => 'التراجع لا يقلل عدد الأخطاء';

  @override
  String cellEmpty(int row, int column) {
    return 'الصف $row، العمود $column، فارغ';
  }

  @override
  String cellValue(int row, int column, int value) {
    return 'الصف $row، العمود $column، $value';
  }

  @override
  String remainingLabel(int number, int count) {
    return '$number، متبقٍ $count';
  }

  @override
  String get cleared => 'تم الحل!';

  @override
  String get gameOver => 'انتهت اللعبة';

  @override
  String clearedSub(String difficulty) {
    return 'أكملت مستوى $difficulty';
  }

  @override
  String gameOverSub(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: 'وصلت إلى $max خطأ',
      many: 'وصلت إلى $max خطأً',
      few: 'وصلت إلى $max أخطاء',
      two: 'وصلت إلى $max خطأين',
      one: 'وصلت إلى $max خطأ',
      zero: 'وصلت إلى $max خطأ',
    );
    return '$_temp0';
  }

  @override
  String get newBest => '🏆 رقم قياسي جديد';

  @override
  String get time => 'الوقت';

  @override
  String get mistakeCount => 'الأخطاء';

  @override
  String mistakeTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مرة',
      many: '$count مرة',
      few: '$count مرات',
      two: '$count مرتان',
      one: '$count مرة',
      zero: '$count مرة',
    );
    return '$_temp0';
  }

  @override
  String get difficulty => 'الصعوبة';

  @override
  String get home => 'الرئيسية';

  @override
  String get all => 'الكل';

  @override
  String get bestRecords => 'أفضل الأوقات';

  @override
  String get bestRecordsSub => 'أسرع وقت حل لكل مستوى';

  @override
  String recentRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'السجلات الأخيرة ($count)',
      many: 'السجلات الأخيرة ($count)',
      few: 'السجلات الأخيرة ($count)',
      two: 'السجلات الأخيرة ($count)',
      one: 'السجلات الأخيرة ($count)',
      zero: 'السجلات الأخيرة ($count)',
    );
    return '$_temp0';
  }

  @override
  String get noRecords => 'لا توجد سجلات بعد';

  @override
  String get noRecordsSub => 'حُلّ لغزًا لتراه هنا';

  @override
  String get clearTime => 'وقت الحل';

  @override
  String get checkOff => 'بلا تحقق';

  @override
  String recordMistakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count خطأ',
      many: '$count خطأً',
      few: '$count أخطاء',
      two: '$count خطأان',
      one: '$count خطأ',
      zero: '$count خطأ',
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
  String get clearAll => 'حذف الكل';

  @override
  String get clearAllTitle => 'هل تريد حذف جميع السجلات؟';

  @override
  String get clearAllBody => 'لا يمكن استعادة السجلات المحذوفة.';

  @override
  String get delete => 'حذف';

  @override
  String get instantCheckDefault => 'التحقق الفوري افتراضيًا';

  @override
  String get instantCheckDesc => 'إظهار الإدخالات الخاطئة فور إدخالها';

  @override
  String get soundEffects => 'المؤثرات الصوتية';

  @override
  String get soundEffectsDesc => 'أصوات الإدخال والخطأ والإكمال';

  @override
  String get privacyOptions => 'خيارات الخصوصية';

  @override
  String get privacyOptionsDesc =>
      'راجع إعدادات موافقتك على الإعلانات أو غيّرها';

  @override
  String get privacyPolicy => 'سياسة الخصوصية';

  @override
  String get openLinkFailed => 'تعذّر فتح الرابط';

  @override
  String get appVersion => 'إصدار التطبيق';

  @override
  String get footer => 'World Sudoku';

  @override
  String get difficultyEasy => 'سهل';

  @override
  String get difficultyNormal => 'متوسط';

  @override
  String get difficultyHard => 'صعب';

  @override
  String get difficultyExpert => 'خبير';

  @override
  String get difficultyHell => 'جحيم';

  @override
  String get hint => 'تلميح';

  @override
  String get hintUse => 'استخدام تلميح';

  @override
  String get hintRankingWarn =>
      'استخدام التلميح يستبعد هذه اللعبة من ترتيب هذا الأسبوع';

  @override
  String get rewardHintTitle => 'شاهد إعلانًا واحصل على تلميح';

  @override
  String get rewardHintBody =>
      'شاهد إعلانًا قصيرًا حتى النهاية لتحصل على تلميح واحد. تعود التلميحات المجانية إلى 3 غدًا.';

  @override
  String get rewardContinueBody =>
      'شاهد إعلانًا قصيرًا حتى النهاية لتصفير الأخطاء ومواصلة اللعب.';

  @override
  String get watchAd => 'شاهد إعلانًا';

  @override
  String get adLoading => 'جارٍ تحميل الإعلان…';

  @override
  String get adUnavailable => 'يتعذّر تحميل إعلان الآن';

  @override
  String get adNotCompleted => 'شاهد الإعلان حتى النهاية لتحصل على المكافأة';

  @override
  String get continueAfterFail => 'تابع اللعب';

  @override
  String get continueWithAd => 'شاهد إعلانًا لمواصلة اللعب';

  @override
  String get weeklyTitle => 'تحدي الأسبوع';

  @override
  String weeklyWeekLabel(int week) {
    return 'الأسبوع $week';
  }

  @override
  String weeklyEndsAt(String date) {
    return 'حتى $date';
  }

  @override
  String get weeklyRule => 'لا تُحتسب في الترتيب إلا الحلول دون تلميحات';

  @override
  String weeklyClearedCount(int done, int total) {
    return 'مكتمل $done/$total';
  }

  @override
  String get weeklyChallenge => 'العب';

  @override
  String get weeklyRetry => 'العب مجددًا';

  @override
  String get weeklyNotPlayed => 'لم تلعب بعد';

  @override
  String get weeklyInProgress => 'جارية';

  @override
  String get weeklyNoLeader => 'لا يوجد متصدّر بعد';

  @override
  String get weeklyLoadFailed => 'تعذّر تحميل الترتيب';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get weeklyYouAreFirst => 'أنت الأول!';

  @override
  String weeklyMyBest(String time) {
    return 'أفضل وقت لي هذا الأسبوع $time';
  }

  @override
  String get weeklySending => 'جارٍ الإرسال — سيكتمل عند الاتصال بالإنترنت';

  @override
  String get weeklyRank1 => 'الأول هذا الأسبوع!';

  @override
  String get weeklyHintExcluded => 'استُخدم تلميح — خارج ترتيب هذا الأسبوع';

  @override
  String get weeklyLastWeek => 'لغز الأسبوع الماضي — لم يُسجَّل';

  @override
  String get rankingExcluded => 'خارج الترتيب';

  @override
  String get anonymous => 'مجهول';

  @override
  String get weeklyReport => 'الإبلاغ عن اسم مستعار';

  @override
  String get nickname => 'الاسم المستعار';

  @override
  String get nicknameSet => 'تعيين اسم مستعار';

  @override
  String get nicknameChange => 'تغيير';

  @override
  String get nicknameHelper => 'يظهر في لوحة المتصدّرين';

  @override
  String get nicknameTooShort => 'استخدم حرفين على الأقل';

  @override
  String get nicknameInvalid => 'الأحرف والأرقام والمسافات و_ فقط';

  @override
  String get nicknameBanned => 'هذا الاسم المستعار غير مسموح به';

  @override
  String get save => 'حفظ';

  @override
  String get worldTitle => 'تحدي العالم';

  @override
  String get worldCardSub => 'اختر مدينة وانطلق نحو المركز الأول هذا الشهر';

  @override
  String worldChampCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'الأول في $count مدينة',
      many: 'الأول في $count مدينة',
      few: 'الأول في $count مدن',
      two: 'الأول في مدينتين',
      one: 'الأول في مدينة واحدة',
      zero: 'الأول في $count مدينة',
    );
    return '$_temp0';
  }

  @override
  String worldMonth(String month) {
    return 'تحدي $month';
  }

  @override
  String get worldSearchHint => 'ابحث عن مدن أو دول';

  @override
  String get worldSearchEmpty => 'لا توجد مدن مطابقة';

  @override
  String get worldMapHint => 'حرّك الخريطة واضغط على مدينة';

  @override
  String get worldLegendOpen => 'متاحة';

  @override
  String get worldLegendPlayed => 'لعبتها';

  @override
  String get worldLegendChamp => 'أنا الأول';

  @override
  String get worldLoadFailed => 'تعذّر تحميل الخريطة';

  @override
  String get cityRule =>
      'في كل مدينة ومستوى صعوبة، المحاولة الأولى هذا الشهر مجانية. تحتاج إلى تذكرة لإعادة المحاولة.';

  @override
  String get cityLoadFailed => 'تعذّر تحميل أرقام المركز الأول';

  @override
  String get cityChallenge => 'تحدَّ!';

  @override
  String get cityRetry => 'أعد المحاولة';

  @override
  String cityRetryPrice(String price) {
    return 'أعد المحاولة $price';
  }

  @override
  String get cityUseTicket => 'استخدم تذكرة';

  @override
  String cityTickets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تذكرة',
      many: '$count تذكرة',
      few: '$count تذاكر',
      two: 'تذكرتان',
      one: 'تذكرة واحدة',
      zero: 'لا تذاكر',
    );
    return '$_temp0';
  }

  @override
  String get cityResume => 'تابِع';

  @override
  String cityMyTime(String time) {
    return 'وقتي $time';
  }

  @override
  String get cityMyFailed => 'فشل التحدي';

  @override
  String get cityMyEnded => 'انتهى دون وقت';

  @override
  String get cityOnlineRequired => 'يلزم الاتصال بالإنترنت لخوض التحدي';

  @override
  String get cityStartFailed => 'تعذّر بدء التحدي. يُرجى المحاولة لاحقًا';

  @override
  String get cityWarnTitle => 'هل تبدأ التحدي؟';

  @override
  String get cityWarnNoPause =>
      'بعد البدء لا يمكنك الإيقاف المؤقت. يستمر الوقت حتى إذا غادرت التطبيق.';

  @override
  String cityWarnRules(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: 'بلا تلميحات. ينتهي التحدي بعد $max خطأ.',
      many: 'بلا تلميحات. ينتهي التحدي بعد $max خطأً.',
      few: 'بلا تلميحات. ينتهي التحدي بعد $max أخطاء.',
      two: 'بلا تلميحات. ينتهي التحدي بعد خطأين.',
      one: 'بلا تلميحات. ينتهي التحدي بعد خطأ واحد.',
      zero: 'بلا تلميحات. ينتهي التحدي بعد $max أخطاء.',
    );
    return '$_temp0';
  }

  @override
  String get cityWarnReady => 'ابدأ عندما تستطيع الإكمال دفعة واحدة';

  @override
  String cityChip(String city) {
    return 'تحدي $city';
  }

  @override
  String get cityLeaveTitle => 'هل تغادر التحدي؟';

  @override
  String get cityLeaveBody =>
      'يستمر الوقت في الجريان. يمكنك المتابعة من اللعبة الجارية في الشاشة الرئيسية.';

  @override
  String get cityLeave => 'مغادرة';

  @override
  String cityResultChampion(String city) {
    return 'الأول في $city هذا الشهر!';
  }

  @override
  String cityResultNotChampion(String nick, String time) {
    return 'الأول: $nick · $time';
  }

  @override
  String get citySending => 'جارٍ التحقق من وقتك…';

  @override
  String get cityRejected => 'تعذّر التحقق من وقتك، لذا لم يُسجَّل';

  @override
  String get citySendFailed => 'انقطع الاتصال فلم يُرسَل وقتك';

  @override
  String get cityBackToMap => 'تحدَّ مدينة أخرى';

  @override
  String get worldRandomCity => 'مدينة عشوائية';
}
