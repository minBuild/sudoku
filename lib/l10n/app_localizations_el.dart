// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Modern Greek (`el`).
class AppLocalizationsEl extends AppLocalizations {
  AppLocalizationsEl([String locale = 'el']) : super(locale);

  @override
  String get appTitle => 'World Sudoku';

  @override
  String get tagline =>
      'Ήρεμη συγκέντρωση, ένα καθημερινό διάλειμμα για το μυαλό';

  @override
  String get newGame => 'Νέο παιχνίδι';

  @override
  String get records => 'Ιστορικό';

  @override
  String get settings => 'Ρυθμίσεις';

  @override
  String get continueTitle => 'Παιχνίδι σε εξέλιξη';

  @override
  String continueDetail(double progress, String time) {
    final intl.NumberFormat progressNumberFormat =
        intl.NumberFormat.percentPattern(localeName);
    final String progressString = progressNumberFormat.format(progress);

    return '$progressString ολοκληρώθηκε · $time πέρασαν';
  }

  @override
  String get overwriteTitle => 'Έναρξη νέου παιχνιδιού;';

  @override
  String get overwriteBody => 'Το παιχνίδι σε εξέλιξη θα χαθεί.';

  @override
  String get saveIncompatible =>
      'Ένα αποθηκευμένο παιχνίδι από παλαιότερη έκδοση δεν μπορούσε να συνεχιστεί και διαγράφηκε.';

  @override
  String get cancel => 'Ακύρωση';

  @override
  String get removeAds => 'Κατάργηση διαφημίσεων';

  @override
  String removeAdsWithPrice(String price) {
    return 'Κατάργηση διαφημίσεων $price';
  }

  @override
  String get removeAdsDesc => 'Μία αγορά, χωρίς διαφημίσεις για πάντα';

  @override
  String get removeAdsLongDesc =>
      'Καταργήστε μόνιμα όλες τις διαφημίσεις με μία αγορά και συγκεντρωθείτε πλήρως στον γρίφο.';

  @override
  String get adsRemoved => 'Οι διαφημίσεις καταργήθηκαν';

  @override
  String get purchasePending => 'Επεξεργασία';

  @override
  String get storeUnavailable => 'Δεν είναι δυνατή η σύνδεση με το κατάστημα';

  @override
  String get restorePurchases => 'Επαναφορά αγορών';

  @override
  String get restoreRequested => 'Έλεγχος ιστορικού αγορών';

  @override
  String get purchaseFailed =>
      'Η πληρωμή δεν ολοκληρώθηκε. Δοκιμάστε ξανά αργότερα';

  @override
  String get restoreFailed =>
      'Δεν ήταν δυνατή η επαναφορά αγορών. Δοκιμάστε ξανά αργότερα';

  @override
  String get restoreNone => 'Δεν υπάρχουν αγορές για επαναφορά';

  @override
  String get resultRemoveAdsLine => 'Θέλετε να παίζετε χωρίς διαφημίσεις;';

  @override
  String get chooseDifficulty => 'Επιλογή δυσκολίας';

  @override
  String difficultyRule(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: 'Τέλος μετά από $max λάθη · Η αναίρεση δεν μειώνει τα λάθη',
      one: 'Τέλος μετά από $max λάθος · Η αναίρεση δεν μειώνει τα λάθη',
    );
    return '$_temp0';
  }

  @override
  String get preparing => 'Ξεκινάμε σε λίγο';

  @override
  String get preparingSub => 'Δημιουργία νέου γρίφου…';

  @override
  String get puzzleFailed =>
      'Δεν ήταν δυνατή η δημιουργία γρίφου. Δοκιμάστε ξανά';

  @override
  String get back => 'Πίσω';

  @override
  String get more => 'Περισσότερα';

  @override
  String get restartSame => 'Από την αρχή';

  @override
  String get restartConfirmTitle => 'Να ξεκινήσει αυτός ο γρίφος από την αρχή;';

  @override
  String get restartConfirmBody =>
      'Οι αριθμοί, ο χρόνος και τα λάθη θα μηδενιστούν.';

  @override
  String get instantCheck => 'Άμεσος έλεγχος';

  @override
  String mistakes(int count, int max) {
    return 'Λάθη $count/$max';
  }

  @override
  String get undo => 'Αναίρεση';

  @override
  String get erase => 'Σβήσιμο';

  @override
  String get memo => 'Σημειώσεις';

  @override
  String get memoOn => 'Σημειώσεις ΝΑΙ';

  @override
  String get mistakeKept => 'Η αναίρεση δεν μειώνει τον αριθμό λαθών';

  @override
  String cellEmpty(int row, int column) {
    return 'Γραμμή $row, στήλη $column, κενό';
  }

  @override
  String cellValue(int row, int column, int value) {
    return 'Γραμμή $row, στήλη $column, $value';
  }

  @override
  String remainingLabel(int number, int count) {
    return '$number, απομένουν $count';
  }

  @override
  String get cleared => 'Λύθηκε!';

  @override
  String get gameOver => 'Τέλος παιχνιδιού';

  @override
  String clearedSub(String difficulty) {
    return 'Ολοκληρώσατε το επίπεδο $difficulty';
  }

  @override
  String gameOverSub(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: 'Φτάσατε τα $max λάθη',
      one: 'Φτάσατε τα $max λάθος',
    );
    return '$_temp0';
  }

  @override
  String get newBest => '🏆 Νέο ρεκόρ';

  @override
  String get time => 'Χρόνος';

  @override
  String get mistakeCount => 'Λάθη';

  @override
  String mistakeTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count φορές',
      one: '$count φορά',
    );
    return '$_temp0';
  }

  @override
  String get difficulty => 'Δυσκολία';

  @override
  String get home => 'Αρχική';

  @override
  String get all => 'Όλα';

  @override
  String get bestRecords => 'Καλύτεροι χρόνοι';

  @override
  String get bestRecordsSub => 'Ταχύτερος χρόνος ανά δυσκολία';

  @override
  String recentRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Πρόσφατα παιχνίδια ($count)',
      one: 'Πρόσφατο παιχνίδι ($count)',
    );
    return '$_temp0';
  }

  @override
  String get noRecords => 'Δεν υπάρχει ιστορικό ακόμη';

  @override
  String get noRecordsSub => 'Λύστε έναν γρίφο για να εμφανιστεί εδώ';

  @override
  String get clearTime => 'Χρόνος λύσης';

  @override
  String get checkOff => 'Χωρίς έλεγχο';

  @override
  String recordMistakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count λάθη',
      one: '$count λάθος',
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
  String get clearAll => 'Διαγραφή όλων';

  @override
  String get clearAllTitle => 'Διαγραφή όλου του ιστορικού;';

  @override
  String get clearAllBody => 'Το διαγραμμένο ιστορικό δεν μπορεί να ανακτηθεί.';

  @override
  String get delete => 'Διαγραφή';

  @override
  String get instantCheckDefault => 'Άμεσος έλεγχος από προεπιλογή';

  @override
  String get instantCheckDesc => 'Εμφάνιση λανθασμένων αριθμών αμέσως';

  @override
  String get soundEffects => 'Ηχητικά εφέ';

  @override
  String get soundEffectsDesc => 'Ήχοι εισαγωγής, λάθους και ολοκλήρωσης';

  @override
  String get privacyOptions => 'Επιλογές απορρήτου';

  @override
  String get privacyOptionsDesc =>
      'Ελέγξτε ή αλλάξτε τις ρυθμίσεις συναίνεσης για διαφημίσεις';

  @override
  String get privacyPolicy => 'Πολιτική απορρήτου';

  @override
  String get openLinkFailed => 'Δεν ήταν δυνατό το άνοιγμα του συνδέσμου';

  @override
  String get appVersion => 'Έκδοση εφαρμογής';

  @override
  String get footer => 'World Sudoku';

  @override
  String get difficultyEasy => 'Εύκολο';

  @override
  String get difficultyNormal => 'Μέτριο';

  @override
  String get difficultyHard => 'Δύσκολο';

  @override
  String get difficultyExpert => 'Ειδικός';

  @override
  String get difficultyHell => 'Κόλαση';

  @override
  String get hint => 'Υπόδειξη';

  @override
  String get hintUse => 'Χρήση υπόδειξης';

  @override
  String get hintRankingWarn =>
      'Αν χρησιμοποιήσετε υπόδειξη, το παιχνίδι εξαιρείται από την κατάταξη της εβδομάδας';

  @override
  String get rewardHintTitle => 'Δείτε διαφήμιση για υπόδειξη';

  @override
  String get rewardHintBody =>
      'Δείτε μια σύντομη διαφήμιση μέχρι το τέλος για να πάρετε 1 υπόδειξη. Οι δωρεάν υποδείξεις γίνονται ξανά 3 αύριο.';

  @override
  String get rewardContinueBody =>
      'Δείτε μια σύντομη διαφήμιση μέχρι το τέλος για να μηδενιστούν τα λάθη και να συνεχίσετε.';

  @override
  String get watchAd => 'Προβολή διαφήμισης';

  @override
  String get adLoading => 'Φόρτωση διαφήμισης…';

  @override
  String get adUnavailable => 'Δεν είναι δυνατή η φόρτωση διαφήμισης τώρα';

  @override
  String get adNotCompleted =>
      'Δείτε τη διαφήμιση μέχρι το τέλος για να πάρετε την ανταμοιβή';

  @override
  String get continueAfterFail => 'Συνέχεια';

  @override
  String get continueWithAd => 'Διαφήμιση και συνέχεια';

  @override
  String get weeklyTitle => 'Εβδομαδιαία πρόκληση';

  @override
  String weeklyWeekLabel(int week) {
    return 'Εβδομάδα $week';
  }

  @override
  String weeklyEndsAt(String date) {
    return 'Έως $date';
  }

  @override
  String get weeklyRule =>
      'Στην κατάταξη μπαίνουν μόνο λύσεις χωρίς υποδείξεις';

  @override
  String weeklyClearedCount(int done, int total) {
    return 'Λύθηκαν $done/$total';
  }

  @override
  String get weeklyChallenge => 'Παίξτε';

  @override
  String get weeklyRetry => 'Παίξτε ξανά';

  @override
  String get weeklyNotPlayed => 'Δεν έχετε παίξει ακόμα';

  @override
  String get weeklyInProgress => 'Σε εξέλιξη';

  @override
  String get weeklyNoLeader => 'Κανείς πρώτος ακόμα';

  @override
  String get weeklyLoadFailed => 'Δεν ήταν δυνατή η φόρτωση της κατάταξης';

  @override
  String get retry => 'Επανάληψη';

  @override
  String get weeklyYouAreFirst => 'Πρώτη θέση!';

  @override
  String weeklyMyBest(String time) {
    return 'Το καλύτερό μου αυτή την εβδομάδα $time';
  }

  @override
  String get weeklySending => 'Αποστολή — θα ολοκληρωθεί όταν συνδεθείτε';

  @override
  String get weeklyRank1 => 'Πρώτη θέση αυτή την εβδομάδα!';

  @override
  String get weeklyHintExcluded =>
      'Χρησιμοποιήθηκε υπόδειξη — εκτός κατάταξης αυτή την εβδομάδα';

  @override
  String get weeklyLastWeek =>
      'Γρίφος της περασμένης εβδομάδας — δεν καταγράφηκε';

  @override
  String get rankingExcluded => 'Εκτός κατάταξης';

  @override
  String get anonymous => 'Ανώνυμος';

  @override
  String get weeklyReport => 'Αναφορά ψευδωνύμου';

  @override
  String get nickname => 'Ψευδώνυμο';

  @override
  String get nicknameSet => 'Ορισμός ψευδωνύμου';

  @override
  String get nicknameChange => 'Αλλαγή';

  @override
  String get nicknameHelper => 'Εμφανίζεται στην κατάταξη';

  @override
  String get nicknameTooShort => 'Τουλάχιστον 2 χαρακτήρες';

  @override
  String get nicknameInvalid => 'Μόνο γράμματα, αριθμοί, κενά και _';

  @override
  String get nicknameBanned => 'Αυτό το ψευδώνυμο δεν επιτρέπεται';

  @override
  String get save => 'Αποθήκευση';

  @override
  String get worldTitle => 'Παγκόσμια πρόκληση';

  @override
  String get worldCardSub =>
      'Διάλεξε πόλη και κυνήγησε την 1η θέση της εβδομάδας';

  @override
  String worldChampCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '1η θέση σε $count πόλεις',
      one: '1η θέση σε $count πόλη',
    );
    return '$_temp0';
  }

  @override
  String get worldSearchHint => 'Αναζήτηση πόλεων ή χωρών';

  @override
  String get worldSearchEmpty => 'Δεν βρέθηκαν πόλεις';

  @override
  String get worldMapHint => 'Μετακίνησε τον χάρτη και πάτησε μια πόλη';

  @override
  String get worldLegendOpen => 'Ανοιχτή';

  @override
  String get worldLegendPlayed => 'Παιγμένη';

  @override
  String get worldLegendChamp => 'Είμαι 1ος';

  @override
  String get worldLoadFailed => 'Δεν ήταν δυνατή η φόρτωση του χάρτη';

  @override
  String get cityRule =>
      'Σε κάθε πόλη και δυσκολία η πρώτη προσπάθεια της εβδομάδας είναι δωρεάν. Για νέα προσπάθεια χρειάζεσαι εισιτήριο.';

  @override
  String get cityLoadFailed => 'Δεν ήταν δυνατή η φόρτωση των ρεκόρ';

  @override
  String get cityChallenge => 'Πρόκληση!';

  @override
  String get cityRetry => 'Ξανά';

  @override
  String cityRetryPrice(String price) {
    return 'Ξανά $price';
  }

  @override
  String get cityUseTicket => 'Χρήση εισιτηρίου';

  @override
  String cityTickets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count εισιτήρια',
      one: '$count εισιτήριο',
    );
    return '$_temp0';
  }

  @override
  String get cityResume => 'Συνέχεια';

  @override
  String cityMyTime(String time) {
    return 'Ο χρόνος μου $time';
  }

  @override
  String get cityMyFailed => 'Η πρόκληση απέτυχε';

  @override
  String get cityMyEnded => 'Τελείωσε χωρίς χρόνο';

  @override
  String get cityOnlineRequired =>
      'Για την πρόκληση χρειάζεται σύνδεση στο διαδίκτυο';

  @override
  String get cityStartFailed =>
      'Δεν ήταν δυνατή η έναρξη της πρόκλησης. Δοκίμασε ξανά αργότερα';

  @override
  String get cityWarnTitle => 'Έναρξη πρόκλησης;';

  @override
  String get cityWarnNoPause =>
      'Μετά την έναρξη δεν υπάρχει παύση. Ο χρόνος τρέχει ακόμη κι αν βγεις από την εφαρμογή.';

  @override
  String cityWarnRules(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: 'Χωρίς βοήθειες. Η πρόκληση τελειώνει μετά από $max λάθη.',
      one: 'Χωρίς βοήθειες. Η πρόκληση τελειώνει μετά από $max λάθος.',
    );
    return '$_temp0';
  }

  @override
  String get cityWarnReady => 'Ξεκίνα όταν μπορείς να τελειώσεις μονορούφι';

  @override
  String cityChip(String city) {
    return 'Πρόκληση $city';
  }

  @override
  String get cityLeaveTitle => 'Έξοδος από την πρόκληση;';

  @override
  String get cityLeaveBody =>
      'Ο χρόνος συνεχίζει να τρέχει. Μπορείς να συνεχίσεις από το παιχνίδι σε εξέλιξη στην αρχική οθόνη.';

  @override
  String get cityLeave => 'Έξοδος';

  @override
  String cityResultChampion(String city) {
    return '1η θέση στην πόλη $city αυτή την εβδομάδα!';
  }

  @override
  String get cityPrevChamp => 'Προηγούμενη 1η θέση';

  @override
  String cityResultNotChampion(String nick, String time) {
    return '1η θέση: $nick · $time';
  }

  @override
  String get citySending => 'Έλεγχος χρόνου…';

  @override
  String get cityRejected =>
      'Ο χρόνος σου δεν επαληθεύτηκε και δεν καταγράφηκε';

  @override
  String get citySendFailed => 'Η σύνδεση χάθηκε και ο χρόνος σου δεν στάλθηκε';

  @override
  String get cityBackToMap => 'Άλλη πόλη';

  @override
  String get worldRandomCity => 'Τυχαία πόλη';
}
