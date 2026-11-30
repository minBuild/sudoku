// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Czech (`cs`).
class AppLocalizationsCs extends AppLocalizations {
  AppLocalizationsCs([String locale = 'cs']) : super(locale);

  @override
  String get appTitle => 'World Sudoku';

  @override
  String get tagline => 'Klidné soustředění, každodenní odpočinek pro mysl';

  @override
  String get newGame => 'Nová hra';

  @override
  String get records => 'Záznamy';

  @override
  String get settings => 'Nastavení';

  @override
  String get continueTitle => 'Rozehraná hra';

  @override
  String continueDetail(double progress, String time) {
    final intl.NumberFormat progressNumberFormat =
        intl.NumberFormat.percentPattern(localeName);
    final String progressString = progressNumberFormat.format(progress);

    return 'Hotovo $progressString · uplynulo $time';
  }

  @override
  String get overwriteTitle => 'Začít novou hru?';

  @override
  String get overwriteBody => 'Rozehraná hra bude ztracena.';

  @override
  String get saveIncompatible =>
      'Uloženou hru ze starší verze nebylo možné obnovit, proto byla smazána.';

  @override
  String get cancel => 'Zrušit';

  @override
  String get removeAds => 'Odstranit reklamy';

  @override
  String removeAdsWithPrice(String price) {
    return 'Odstranit reklamy $price';
  }

  @override
  String get removeAdsDesc => 'Jeden nákup, navždy bez reklam';

  @override
  String get removeAdsLongDesc =>
      'Jediným nákupem trvale odstraníte všechny reklamy a plně se soustředíte na hádanku.';

  @override
  String get adsRemoved => 'Reklamy odstraněny';

  @override
  String get purchasePending => 'Zpracovává se';

  @override
  String get storeUnavailable => 'Nelze se připojit k obchodu';

  @override
  String get restorePurchases => 'Obnovit nákupy';

  @override
  String get restoreRequested => 'Kontrolujeme historii nákupů';

  @override
  String get purchaseFailed =>
      'Platbu se nepodařilo dokončit. Zkuste to prosím později';

  @override
  String get restoreFailed =>
      'Nákupy se nepodařilo obnovit. Zkuste to prosím později';

  @override
  String get restoreNone => 'Žádné nákupy k obnovení';

  @override
  String get resultRemoveAdsLine => 'Chcete hrát bez reklam?';

  @override
  String get chooseDifficulty => 'Vyberte obtížnost';

  @override
  String difficultyRule(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: 'Hra končí po $max chybách · Zpět počet chyb nesníží',
      many: 'Hra končí po $max chybách · Zpět počet chyb nesníží',
      few: 'Hra končí po $max chybách · Zpět počet chyb nesníží',
      one: 'Hra končí po $max chybě · Zpět počet chyb nesníží',
    );
    return '$_temp0';
  }

  @override
  String get preparing => 'Za chvíli začínáme';

  @override
  String get preparingSub => 'Vytváříme novou hádanku…';

  @override
  String get puzzleFailed => 'Hádanku se nepodařilo vytvořit. Zkuste to znovu';

  @override
  String get back => 'Zpět';

  @override
  String get more => 'Více';

  @override
  String get restartSame => 'Začít znovu';

  @override
  String get restartConfirmTitle => 'Začít tuto hádanku od začátku?';

  @override
  String get restartConfirmBody => 'Zadaná čísla, čas i chyby se vynulují.';

  @override
  String get instantCheck => 'Okamžitá kontrola';

  @override
  String mistakes(int count, int max) {
    return 'Chyby $count/$max';
  }

  @override
  String get undo => 'Vrátit';

  @override
  String get erase => 'Smazat';

  @override
  String get memo => 'Poznámky';

  @override
  String get memoOn => 'Poznámky ZAP';

  @override
  String get mistakeKept => 'Vrácení tahu počet chyb nesníží';

  @override
  String cellEmpty(int row, int column) {
    return 'Řádek $row, sloupec $column, prázdné';
  }

  @override
  String cellValue(int row, int column, int value) {
    return 'Řádek $row, sloupec $column, $value';
  }

  @override
  String remainingLabel(int number, int count) {
    return '$number, zbývá $count';
  }

  @override
  String get cleared => 'Vyřešeno!';

  @override
  String get gameOver => 'Konec hry';

  @override
  String clearedSub(String difficulty) {
    return 'Zvládli jste obtížnost $difficulty';
  }

  @override
  String gameOverSub(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: 'Dosáhli jste $max chyb',
      many: 'Dosáhli jste $max chyb',
      few: 'Dosáhli jste $max chyb',
      one: 'Dosáhli jste $max chyby',
    );
    return '$_temp0';
  }

  @override
  String get newBest => '🏆 Nový rekord';

  @override
  String get time => 'Čas';

  @override
  String get mistakeCount => 'Chyby';

  @override
  String mistakeTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count×',
      many: '$count×',
      few: '$count×',
      one: '$count×',
    );
    return '$_temp0';
  }

  @override
  String get difficulty => 'Obtížnost';

  @override
  String get home => 'Domů';

  @override
  String get all => 'Vše';

  @override
  String get bestRecords => 'Nejlepší časy';

  @override
  String get bestRecordsSub => 'Nejrychlejší čas pro každou obtížnost';

  @override
  String recentRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nedávné hry ($count)',
      many: 'Nedávné hry ($count)',
      few: 'Nedávné hry ($count)',
      one: 'Nedávná hra ($count)',
    );
    return '$_temp0';
  }

  @override
  String get noRecords => 'Zatím žádné záznamy';

  @override
  String get noRecordsSub => 'Vyřešte hádanku a uvidíte ji zde';

  @override
  String get clearTime => 'Čas řešení';

  @override
  String get checkOff => 'Bez kontroly';

  @override
  String recordMistakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chyb',
      many: '$count chyby',
      few: '$count chyby',
      one: '$count chyba',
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
  String get clearAll => 'Smazat vše';

  @override
  String get clearAllTitle => 'Smazat všechny záznamy?';

  @override
  String get clearAllBody => 'Smazané záznamy nelze obnovit.';

  @override
  String get delete => 'Smazat';

  @override
  String get instantCheckDefault => 'Okamžitá kontrola ve výchozím stavu';

  @override
  String get instantCheckDesc => 'Chybné zadání zobrazit hned';

  @override
  String get soundEffects => 'Zvukové efekty';

  @override
  String get soundEffectsDesc => 'Zvuky zadání, chyby a dokončení';

  @override
  String get privacyOptions => 'Možnosti ochrany soukromí';

  @override
  String get privacyOptionsDesc =>
      'Zkontrolujte nebo změňte nastavení souhlasu s reklamami';

  @override
  String get privacyPolicy => 'Zásady ochrany osobních údajů';

  @override
  String get openLinkFailed => 'Odkaz nelze otevřít';

  @override
  String get appVersion => 'Verze aplikace';

  @override
  String get footer => 'World Sudoku';

  @override
  String get difficultyEasy => 'Lehká';

  @override
  String get difficultyNormal => 'Střední';

  @override
  String get difficultyHard => 'Těžká';

  @override
  String get difficultyExpert => 'Expert';

  @override
  String get difficultyHell => 'Peklo';

  @override
  String get hint => 'Nápověda';

  @override
  String get hintUse => 'Použít nápovědu';

  @override
  String get hintRankingWarn =>
      'Použitím nápovědy bude tato hra vyřazena z žebříčku tohoto týdne';

  @override
  String get rewardHintTitle => 'Nápověda za zhlédnutí reklamy';

  @override
  String get rewardHintBody =>
      'Zhlédněte krátkou reklamu až do konce a získáte 1 nápovědu. Bezplatné nápovědy se zítra opět doplní na 3.';

  @override
  String get rewardContinueBody =>
      'Zhlédněte krátkou reklamu až do konce, chyby se vynulují a můžete hrát dál.';

  @override
  String get watchAd => 'Zhlédnout reklamu';

  @override
  String get adLoading => 'Načítání reklamy…';

  @override
  String get adUnavailable => 'Reklamu teď nelze načíst';

  @override
  String get adNotCompleted => 'Odměnu získáte po zhlédnutí celé reklamy';

  @override
  String get continueAfterFail => 'Hrát dál';

  @override
  String get continueWithAd => 'Hrát dál po reklamě';

  @override
  String get weeklyTitle => 'Týdenní výzva';

  @override
  String weeklyWeekLabel(int week) {
    return 'Týden $week';
  }

  @override
  String weeklyEndsAt(String date) {
    return 'Do $date';
  }

  @override
  String get weeklyRule => 'Do žebříčku se počítají jen hry bez nápovědy';

  @override
  String weeklyClearedCount(int done, int total) {
    return 'Vyřešeno $done/$total';
  }

  @override
  String get weeklyChallenge => 'Hrát';

  @override
  String get weeklyRetry => 'Hrát znovu';

  @override
  String get weeklyNotPlayed => 'Zatím nehráno';

  @override
  String get weeklyInProgress => 'Probíhá';

  @override
  String get weeklyNoLeader => 'Zatím nikdo první';

  @override
  String get weeklyLoadFailed => 'Žebříček se nepodařilo načíst';

  @override
  String get retry => 'Zkusit znovu';

  @override
  String get weeklyYouAreFirst => 'Jste první!';

  @override
  String weeklyMyBest(String time) {
    return 'Můj nejlepší čas tento týden $time';
  }

  @override
  String get weeklySending => 'Odesílání — dokončí se, až budete online';

  @override
  String get weeklyRank1 => 'První místo tento týden!';

  @override
  String get weeklyHintExcluded =>
      'Použita nápověda — tento týden mimo žebříček';

  @override
  String get weeklyLastWeek => 'Hádanka z minulého týdne — nezaznamenáno';

  @override
  String get rankingExcluded => 'Mimo žebříček';

  @override
  String get anonymous => 'Anonym';

  @override
  String get weeklyReport => 'Nahlásit přezdívku';

  @override
  String get nickname => 'Přezdívka';

  @override
  String get nicknameSet => 'Nastavit přezdívku';

  @override
  String get nicknameChange => 'Změnit';

  @override
  String get nicknameHelper => 'Zobrazí se v žebříčku';

  @override
  String get nicknameTooShort => 'Zadejte alespoň 2 znaky';

  @override
  String get nicknameInvalid => 'Jen písmena, číslice, mezery a _';

  @override
  String get nicknameBanned => 'Tuto přezdívku nelze použít';

  @override
  String get save => 'Uložit';

  @override
  String get worldTitle => 'Světová výzva';

  @override
  String get worldCardSub => 'Vyberte město a zabojujte o 1. místo měsíce';

  @override
  String worldChampCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '1. místo v $count městech',
      many: '1. místo v $count města',
      few: '1. místo ve $count městech',
      one: '1. místo v $count městě',
    );
    return '$_temp0';
  }

  @override
  String worldMonth(String month) {
    return 'Výzva: $month';
  }

  @override
  String get worldSearchHint => 'Hledat města nebo země';

  @override
  String get worldSearchEmpty => 'Žádné odpovídající město';

  @override
  String get worldMapHint => 'Posuňte mapu a klepněte na město';

  @override
  String get worldLegendOpen => 'Otevřené';

  @override
  String get worldLegendPlayed => 'Hrané';

  @override
  String get worldLegendChamp => 'Moje 1. místo';

  @override
  String get worldLoadFailed => 'Mapu se nepodařilo načíst';

  @override
  String get cityRule =>
      'V každém městě a obtížnosti je první pokus v měsíci zdarma. Další pokus vyžaduje vstupenku.';

  @override
  String get cityLoadFailed => 'Rekordy se nepodařilo načíst';

  @override
  String get cityChallenge => 'Do toho!';

  @override
  String get cityRetry => 'Znovu';

  @override
  String cityRetryPrice(String price) {
    return 'Znovu $price';
  }

  @override
  String get cityUseTicket => 'Použít vstupenku';

  @override
  String cityTickets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vstupenek',
      many: '$count vstupenky',
      few: '$count vstupenky',
      one: '$count vstupenka',
    );
    return '$_temp0';
  }

  @override
  String get cityResume => 'Pokračovat';

  @override
  String cityMyTime(String time) {
    return 'Můj čas $time';
  }

  @override
  String get cityMyFailed => 'Výzva nesplněna';

  @override
  String get cityMyEnded => 'Skončeno bez času';

  @override
  String get cityOnlineRequired => 'K výzvě je potřeba připojení k internetu';

  @override
  String get cityStartFailed =>
      'Výzvu se nepodařilo spustit. Zkuste to prosím později';

  @override
  String get cityWarnTitle => 'Spustit výzvu?';

  @override
  String get cityWarnNoPause =>
      'Po spuštění nelze hru pozastavit. Čas běží, i když aplikaci opustíte.';

  @override
  String cityWarnRules(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: 'Bez nápověd. Výzva končí po $max chybách.',
      many: 'Bez nápověd. Výzva končí po $max chyby.',
      few: 'Bez nápověd. Výzva končí po $max chybách.',
      one: 'Bez nápověd. Výzva končí po $max chybě.',
    );
    return '$_temp0';
  }

  @override
  String get cityWarnReady => 'Začněte, až to zvládnete dořešit najednou';

  @override
  String cityChip(String city) {
    return 'Výzva: $city';
  }

  @override
  String get cityLeaveTitle => 'Opustit výzvu?';

  @override
  String get cityLeaveBody =>
      'Čas běží dál. Pokračovat můžete z rozehrané hry na domovské obrazovce.';

  @override
  String get cityLeave => 'Odejít';

  @override
  String cityResultChampion(String city) {
    return '1. místo ve městě $city tento měsíc!';
  }

  @override
  String cityResultNotChampion(String nick, String time) {
    return '1. místo: $nick · $time';
  }

  @override
  String get citySending => 'Ověřujeme čas…';

  @override
  String get cityRejected =>
      'Čas se nepodařilo ověřit, a proto nebyl zaznamenán';

  @override
  String get citySendFailed => 'Spojení se přerušilo, čas nebyl odeslán';

  @override
  String get cityBackToMap => 'Jiné město';

  @override
  String get worldRandomCity => 'Náhodné město';
}
