// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Romanian Moldavian Moldovan (`ro`).
class AppLocalizationsRo extends AppLocalizations {
  AppLocalizationsRo([String locale = 'ro']) : super(locale);

  @override
  String get appTitle => 'World Sudoku';

  @override
  String get tagline => 'Concentrare liniștită, o pauză zilnică pentru minte';

  @override
  String get newGame => 'Joc nou';

  @override
  String get records => 'Istoric';

  @override
  String get settings => 'Setări';

  @override
  String get continueTitle => 'Joc în desfășurare';

  @override
  String continueDetail(double progress, String time) {
    final intl.NumberFormat progressNumberFormat =
        intl.NumberFormat.percentPattern(localeName);
    final String progressString = progressNumberFormat.format(progress);

    return '$progressString completat · $time scurs';
  }

  @override
  String get overwriteTitle => 'Începi un joc nou?';

  @override
  String get overwriteBody => 'Jocul în desfășurare se va pierde.';

  @override
  String get saveIncompatible =>
      'Un joc salvat dintr-o versiune mai veche nu a putut fi reluat, așa că a fost șters.';

  @override
  String get cancel => 'Anulează';

  @override
  String get removeAds => 'Elimină reclamele';

  @override
  String removeAdsWithPrice(String price) {
    return 'Elimină reclamele $price';
  }

  @override
  String get removeAdsDesc =>
      'O singură achiziție, fără reclame pentru totdeauna';

  @override
  String get removeAdsLongDesc =>
      'Elimină definitiv toate reclamele cu o singură achiziție și concentrează-te pe deplin asupra jocului.';

  @override
  String get adsRemoved => 'Reclame eliminate';

  @override
  String get purchasePending => 'Se procesează';

  @override
  String get storeUnavailable => 'Nu se poate conecta la magazin';

  @override
  String get restorePurchases => 'Restabilește achizițiile';

  @override
  String get restoreRequested => 'Se verifică istoricul achizițiilor';

  @override
  String get purchaseFailed =>
      'Plata nu a putut fi finalizată. Încearcă din nou mai târziu';

  @override
  String get restoreFailed =>
      'Achizițiile nu au putut fi restabilite. Încearcă din nou mai târziu';

  @override
  String get restoreNone => 'Nu există achiziții de restabilit';

  @override
  String get resultRemoveAdsLine => 'Vrei să joci fără reclame?';

  @override
  String get chooseDifficulty => 'Alege dificultatea';

  @override
  String difficultyRule(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other:
          'Jocul se termină după $max de greșeli · Anularea nu reduce greșelile',
      few: 'Jocul se termină după $max greșeli · Anularea nu reduce greșelile',
      one: 'Jocul se termină după $max greșeală · Anularea nu reduce greșelile',
    );
    return '$_temp0';
  }

  @override
  String get preparing => 'Începem imediat';

  @override
  String get preparingSub => 'Se generează un joc nou…';

  @override
  String get puzzleFailed => 'Nu s-a putut crea jocul. Încearcă din nou';

  @override
  String get back => 'Înapoi';

  @override
  String get more => 'Mai mult';

  @override
  String get restartSame => 'Reia jocul';

  @override
  String get restartConfirmTitle => 'Reiei acest joc de la început?';

  @override
  String get restartConfirmBody =>
      'Cifrele introduse, timpul și greșelile vor fi resetate.';

  @override
  String get instantCheck => 'Verificare imediată';

  @override
  String mistakes(int count, int max) {
    return 'Greșeli $count/$max';
  }

  @override
  String get undo => 'Anulează';

  @override
  String get erase => 'Șterge';

  @override
  String get memo => 'Notițe';

  @override
  String get memoOn => 'Notițe ACTIV';

  @override
  String get mistakeKept => 'Anularea nu reduce numărul de greșeli';

  @override
  String cellEmpty(int row, int column) {
    return 'Rândul $row, coloana $column, gol';
  }

  @override
  String cellValue(int row, int column, int value) {
    return 'Rândul $row, coloana $column, $value';
  }

  @override
  String remainingLabel(int number, int count) {
    return '$number, au rămas $count';
  }

  @override
  String get cleared => 'Rezolvat!';

  @override
  String get gameOver => 'Joc terminat';

  @override
  String clearedSub(String difficulty) {
    return 'Ai terminat nivelul $difficulty';
  }

  @override
  String gameOverSub(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: 'Ai ajuns la $max de greșeli',
      few: 'Ai ajuns la $max greșeli',
      one: 'Ai ajuns la $max greșeală',
    );
    return '$_temp0';
  }

  @override
  String get newBest => '🏆 Record nou';

  @override
  String get time => 'Timp';

  @override
  String get mistakeCount => 'Greșeli';

  @override
  String mistakeTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de ori',
      few: '$count ori',
      one: '$count dată',
    );
    return '$_temp0';
  }

  @override
  String get difficulty => 'Nivel';

  @override
  String get home => 'Acasă';

  @override
  String get all => 'Toate';

  @override
  String get bestRecords => 'Cei mai buni timpi';

  @override
  String get bestRecordsSub => 'Cel mai rapid timp pe dificultate';

  @override
  String recentRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Jocuri recente ($count)',
      few: 'Jocuri recente ($count)',
      one: 'Joc recent ($count)',
    );
    return '$_temp0';
  }

  @override
  String get noRecords => 'Încă nu există jocuri';

  @override
  String get noRecordsSub => 'Rezolvă un joc ca să-l vezi aici';

  @override
  String get clearTime => 'Timp de rezolvare';

  @override
  String get checkOff => 'Fără verificare';

  @override
  String recordMistakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de greșeli',
      few: '$count greșeli',
      one: '$count greșeală',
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
  String get clearAll => 'Șterge tot';

  @override
  String get clearAllTitle => 'Ștergi tot istoricul?';

  @override
  String get clearAllBody => 'Jocurile șterse nu pot fi recuperate.';

  @override
  String get delete => 'Șterge';

  @override
  String get instantCheckDefault => 'Verificare imediată implicit';

  @override
  String get instantCheckDesc => 'Arată imediat cifrele greșite';

  @override
  String get soundEffects => 'Efecte sonore';

  @override
  String get soundEffectsDesc =>
      'Sunete pentru introducere, greșeală și finalizare';

  @override
  String get privacyOptions => 'Opțiuni de confidențialitate';

  @override
  String get privacyOptionsDesc =>
      'Verifică sau modifică setările de consimțământ pentru reclame';

  @override
  String get privacyPolicy => 'Politica de confidențialitate';

  @override
  String get openLinkFailed => 'Linkul nu a putut fi deschis';

  @override
  String get appVersion => 'Versiunea aplicației';

  @override
  String get footer => 'World Sudoku';

  @override
  String get difficultyEasy => 'Ușor';

  @override
  String get difficultyNormal => 'Mediu';

  @override
  String get difficultyHard => 'Greu';

  @override
  String get difficultyExpert => 'Expert';

  @override
  String get difficultyHell => 'Infern';

  @override
  String get hint => 'Indiciu';

  @override
  String get hintUse => 'Folosește indiciu';

  @override
  String get hintRankingWarn =>
      'Dacă folosești un indiciu, jocul nu intră în clasamentul acestei săptămâni';

  @override
  String get rewardHintTitle => 'Vezi o reclamă pentru un indiciu';

  @override
  String get rewardHintBody =>
      'Urmărește o reclamă scurtă până la final ca să primești 1 indiciu. Mâine vei avea din nou 3 indicii gratuite.';

  @override
  String get rewardContinueBody =>
      'Urmărește o reclamă scurtă până la final ca să resetezi greșelile și să joci în continuare.';

  @override
  String get watchAd => 'Vezi reclama';

  @override
  String get adLoading => 'Se încarcă reclama…';

  @override
  String get adUnavailable => 'Nu se poate încărca o reclamă acum';

  @override
  String get adNotCompleted =>
      'Urmărește reclama până la final ca să primești recompensa';

  @override
  String get continueAfterFail => 'Continuă jocul';

  @override
  String get continueWithAd => 'Vezi o reclamă și continuă';

  @override
  String get weeklyTitle => 'Provocarea săptămânii';

  @override
  String weeklyWeekLabel(int week) {
    return 'Săptămâna $week';
  }

  @override
  String weeklyEndsAt(String date) {
    return 'Până la $date';
  }

  @override
  String get weeklyRule => 'Doar rezolvările fără indicii intră în clasament';

  @override
  String weeklyClearedCount(int done, int total) {
    return 'Rezolvate $done/$total';
  }

  @override
  String get weeklyChallenge => 'Joacă';

  @override
  String get weeklyRetry => 'Joacă din nou';

  @override
  String get weeklyNotPlayed => 'Nejucat încă';

  @override
  String get weeklyInProgress => 'În desfășurare';

  @override
  String get weeklyNoLeader => 'Încă nu există un lider';

  @override
  String get weeklyLoadFailed => 'Clasamentul nu a putut fi încărcat';

  @override
  String get retry => 'Reîncearcă';

  @override
  String get weeklyYouAreFirst => 'Ești pe locul 1!';

  @override
  String weeklyMyBest(String time) {
    return 'Cel mai bun timp al meu săptămâna asta $time';
  }

  @override
  String get weeklySending => 'Se trimite — se va finaliza când ești online';

  @override
  String get weeklyRank1 => 'Locul 1 săptămâna asta!';

  @override
  String get weeklyHintExcluded =>
      'Indiciu folosit — fără clasament săptămâna asta';

  @override
  String get weeklyLastWeek => 'Joc din săptămâna trecută — nu s-a înregistrat';

  @override
  String get rankingExcluded => 'Fără clasament';

  @override
  String get anonymous => 'Anonim';

  @override
  String get weeklyReport => 'Raportează o poreclă';

  @override
  String get nickname => 'Poreclă';

  @override
  String get nicknameSet => 'Setează porecla';

  @override
  String get nicknameChange => 'Schimbă';

  @override
  String get nicknameHelper => 'Afișat în clasament';

  @override
  String get nicknameTooShort => 'Folosește cel puțin 2 caractere';

  @override
  String get nicknameInvalid => 'Doar litere, cifre, spații și _';

  @override
  String get nicknameBanned => 'Această poreclă nu este permisă';

  @override
  String get save => 'Salvează';

  @override
  String get worldTitle => 'Provocare mondială';

  @override
  String get worldCardSub => 'Alege un oraș și luptă pentru locul 1 al lunii';

  @override
  String worldChampCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Locul 1 în $count de orașe',
      few: 'Locul 1 în $count orașe',
      one: 'Locul 1 în $count oraș',
    );
    return '$_temp0';
  }

  @override
  String worldMonth(String month) {
    return 'Provocarea din $month';
  }

  @override
  String get worldSearchHint => 'Caută orașe sau țări';

  @override
  String get worldSearchEmpty => 'Niciun oraș găsit';

  @override
  String get worldMapHint => 'Mută harta și atinge un oraș';

  @override
  String get worldLegendOpen => 'Disponibil';

  @override
  String get worldLegendPlayed => 'Jucat';

  @override
  String get worldLegendChamp => 'Locul meu 1';

  @override
  String get worldLoadFailed => 'Harta nu a putut fi încărcată';

  @override
  String get cityRule =>
      'Pentru fiecare oraș și dificultate, prima încercare din lună e gratuită. Pentru încă una ai nevoie de un bilet.';

  @override
  String get cityLoadFailed => 'Recordurile nu au putut fi încărcate';

  @override
  String get cityChallenge => 'La luptă!';

  @override
  String get cityRetry => 'Din nou';

  @override
  String cityRetryPrice(String price) {
    return 'Din nou $price';
  }

  @override
  String get cityUseTicket => 'Folosește un bilet';

  @override
  String cityTickets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de bilete',
      few: '$count bilete',
      one: '$count bilet',
    );
    return '$_temp0';
  }

  @override
  String get cityResume => 'Continuă';

  @override
  String cityMyTime(String time) {
    return 'Timpul meu $time';
  }

  @override
  String get cityMyFailed => 'Provocare eșuată';

  @override
  String get cityMyEnded => 'Încheiată fără timp';

  @override
  String get cityOnlineRequired =>
      'Pentru o provocare ai nevoie de conexiune la internet';

  @override
  String get cityStartFailed =>
      'Provocarea nu a putut porni. Încearcă din nou mai târziu';

  @override
  String get cityWarnTitle => 'Începi provocarea?';

  @override
  String get cityWarnNoPause =>
      'După start nu poți pune pauză. Timpul curge chiar dacă ieși din aplicație.';

  @override
  String cityWarnRules(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: 'Fără indicii. Provocarea se încheie după $max de greșeli.',
      few: 'Fără indicii. Provocarea se încheie după $max greșeli.',
      one: 'Fără indicii. Provocarea se încheie după $max greșeală.',
    );
    return '$_temp0';
  }

  @override
  String get cityWarnReady => 'Începe când o poți termina dintr-o suflare';

  @override
  String cityChip(String city) {
    return 'Provocare $city';
  }

  @override
  String get cityLeaveTitle => 'Părăsești provocarea?';

  @override
  String get cityLeaveBody =>
      'Timpul continuă să curgă. Poți relua din jocul în curs de pe ecranul principal.';

  @override
  String get cityLeave => 'Ieși';

  @override
  String cityResultChampion(String city) {
    return 'Locul 1 în $city luna aceasta!';
  }

  @override
  String cityResultNotChampion(String nick, String time) {
    return 'Locul 1: $nick · $time';
  }

  @override
  String get citySending => 'Verificăm timpul…';

  @override
  String get cityRejected =>
      'Timpul nu a putut fi verificat, așa că nu a fost înregistrat';

  @override
  String get citySendFailed =>
      'Conexiunea s-a pierdut, timpul nu a fost trimis';

  @override
  String get cityBackToMap => 'Alt oraș';

  @override
  String get worldRandomCity => 'Oraș aleatoriu';
}
