// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Dutch Flemish (`nl`).
class AppLocalizationsNl extends AppLocalizations {
  AppLocalizationsNl([String locale = 'nl']) : super(locale);

  @override
  String get appTitle => 'World Sudoku';

  @override
  String get tagline => 'Rustige focus, een dagelijkse pauze voor je hoofd';

  @override
  String get newGame => 'Nieuw spel';

  @override
  String get records => 'Resultaten';

  @override
  String get settings => 'Instellingen';

  @override
  String get continueTitle => 'Lopend spel';

  @override
  String continueDetail(double progress, String time) {
    final intl.NumberFormat progressNumberFormat =
        intl.NumberFormat.percentPattern(localeName);
    final String progressString = progressNumberFormat.format(progress);

    return '$progressString voltooid · $time verstreken';
  }

  @override
  String get overwriteTitle => 'Een nieuw spel starten?';

  @override
  String get overwriteBody => 'Je lopende spel gaat verloren.';

  @override
  String get saveIncompatible =>
      'Een opgeslagen spel uit een oudere versie kon niet worden hervat en is verwijderd.';

  @override
  String get cancel => 'Annuleren';

  @override
  String get removeAds => 'Advertenties weg';

  @override
  String removeAdsWithPrice(String price) {
    return 'Advertenties weg $price';
  }

  @override
  String get removeAdsDesc => 'Eén aankoop, voor altijd zonder advertenties';

  @override
  String get removeAdsLongDesc =>
      'Verwijder alle advertenties voorgoed met één aankoop en focus volledig op de puzzel.';

  @override
  String get adsRemoved => 'Advertenties verwijderd';

  @override
  String get purchasePending => 'Bezig';

  @override
  String get storeUnavailable => 'Kan geen verbinding maken met de winkel';

  @override
  String get restorePurchases => 'Aankopen herstellen';

  @override
  String get restoreRequested => 'Je aankoopgeschiedenis wordt gecontroleerd';

  @override
  String get purchaseFailed =>
      'De betaling kon niet worden voltooid. Probeer het later opnieuw';

  @override
  String get restoreFailed =>
      'Aankopen konden niet worden hersteld. Probeer het later opnieuw';

  @override
  String get restoreNone => 'Geen aankopen om te herstellen';

  @override
  String get resultRemoveAdsLine => 'Liever spelen zonder advertenties?';

  @override
  String get chooseDifficulty => 'Kies moeilijkheid';

  @override
  String difficultyRule(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other:
          'Spel voorbij na $max fouten · Ongedaan maken vermindert fouten niet',
      one: 'Spel voorbij na $max fout · Ongedaan maken vermindert fouten niet',
    );
    return '$_temp0';
  }

  @override
  String get preparing => 'We beginnen zo';

  @override
  String get preparingSub => 'Nieuwe puzzel wordt gemaakt…';

  @override
  String get puzzleFailed => 'Kan geen puzzel maken. Probeer het opnieuw';

  @override
  String get back => 'Terug';

  @override
  String get more => 'Meer';

  @override
  String get restartSame => 'Opnieuw beginnen';

  @override
  String get restartConfirmTitle => 'Deze puzzel opnieuw beginnen?';

  @override
  String get restartConfirmBody => 'Je invoer, tijd en fouten worden gewist.';

  @override
  String get instantCheck => 'Direct controleren';

  @override
  String mistakes(int count, int max) {
    return 'Fouten $count/$max';
  }

  @override
  String get undo => 'Ongedaan';

  @override
  String get erase => 'Wissen';

  @override
  String get memo => 'Notities';

  @override
  String get memoOn => 'Notities AAN';

  @override
  String get mistakeKept => 'Ongedaan maken vermindert het aantal fouten niet';

  @override
  String cellEmpty(int row, int column) {
    return 'Rij $row, kolom $column, leeg';
  }

  @override
  String cellValue(int row, int column, int value) {
    return 'Rij $row, kolom $column, $value';
  }

  @override
  String remainingLabel(int number, int count) {
    return '$number, nog $count';
  }

  @override
  String get cleared => 'Opgelost!';

  @override
  String get gameOver => 'Spel voorbij';

  @override
  String clearedSub(String difficulty) {
    return 'Je hebt niveau $difficulty voltooid';
  }

  @override
  String gameOverSub(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: 'Je hebt $max fouten bereikt',
      one: 'Je hebt $max fout bereikt',
    );
    return '$_temp0';
  }

  @override
  String get newBest => '🏆 Nieuw record';

  @override
  String get time => 'Tijd';

  @override
  String get mistakeCount => 'Fouten';

  @override
  String mistakeTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count keer',
      one: '$count keer',
    );
    return '$_temp0';
  }

  @override
  String get difficulty => 'Niveau';

  @override
  String get home => 'Start';

  @override
  String get all => 'Alle';

  @override
  String get bestRecords => 'Beste tijden';

  @override
  String get bestRecordsSub => 'Snelste tijd per moeilijkheid';

  @override
  String recentRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Recente spellen ($count)',
      one: 'Recent spel ($count)',
    );
    return '$_temp0';
  }

  @override
  String get noRecords => 'Nog geen resultaten';

  @override
  String get noRecordsSub => 'Los een puzzel op om die hier te zien';

  @override
  String get clearTime => 'Oplostijd';

  @override
  String get checkOff => 'Geen controle';

  @override
  String recordMistakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fouten',
      one: '$count fout',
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
  String get clearAll => 'Alles wissen';

  @override
  String get clearAllTitle => 'Alle resultaten wissen?';

  @override
  String get clearAllBody => 'Gewiste resultaten kunnen niet worden hersteld.';

  @override
  String get delete => 'Wissen';

  @override
  String get instantCheckDefault => 'Standaard direct controleren';

  @override
  String get instantCheckDesc => 'Toon foute invoer meteen';

  @override
  String get soundEffects => 'Geluidseffecten';

  @override
  String get soundEffectsDesc => 'Geluiden bij invoer, fouten en voltooien';

  @override
  String get privacyOptions => 'Privacyopties';

  @override
  String get privacyOptionsDesc =>
      'Bekijk of wijzig je instellingen voor advertentietoestemming';

  @override
  String get privacyPolicy => 'Privacybeleid';

  @override
  String get openLinkFailed => 'Kan de link niet openen';

  @override
  String get appVersion => 'App-versie';

  @override
  String get footer => 'World Sudoku';

  @override
  String get difficultyEasy => 'Makkelijk';

  @override
  String get difficultyNormal => 'Gemiddeld';

  @override
  String get difficultyHard => 'Moeilijk';

  @override
  String get difficultyExpert => 'Expert';

  @override
  String get difficultyHell => 'Hel';

  @override
  String get hint => 'Hint';

  @override
  String get hintUse => 'Hint gebruiken';

  @override
  String get hintRankingWarn =>
      'Met een hint telt dit spel niet mee voor de ranglijst van deze week';

  @override
  String get rewardHintTitle => 'Bekijk een advertentie voor een hint';

  @override
  String get rewardHintBody =>
      'Bekijk een korte advertentie helemaal voor 1 hint. Gratis hints worden morgen weer aangevuld tot 3.';

  @override
  String get rewardContinueBody =>
      'Bekijk een korte advertentie helemaal om je fouten te wissen en verder te spelen.';

  @override
  String get watchAd => 'Advertentie bekijken';

  @override
  String get adLoading => 'Advertentie laden…';

  @override
  String get adUnavailable => 'Kan nu geen advertentie laden';

  @override
  String get adNotCompleted =>
      'Bekijk de advertentie helemaal om de beloning te krijgen';

  @override
  String get continueAfterFail => 'Verder spelen';

  @override
  String get continueWithAd => 'Advertentie bekijken en verder';

  @override
  String get weeklyTitle => 'Weekuitdaging';

  @override
  String weeklyWeekLabel(int week) {
    return 'Week $week';
  }

  @override
  String weeklyEndsAt(String date) {
    return 'Tot $date';
  }

  @override
  String get weeklyRule => 'Alleen oplossingen zonder hints tellen mee';

  @override
  String weeklyClearedCount(int done, int total) {
    return 'Opgelost $done/$total';
  }

  @override
  String get weeklyChallenge => 'Spelen';

  @override
  String get weeklyRetry => 'Opnieuw spelen';

  @override
  String get weeklyNotPlayed => 'Nog niet gespeeld';

  @override
  String get weeklyInProgress => 'Bezig';

  @override
  String get weeklyNoLeader => 'Nog geen nummer 1';

  @override
  String get weeklyLoadFailed => 'Ranglijst kon niet worden geladen';

  @override
  String get retry => 'Opnieuw proberen';

  @override
  String get weeklyYouAreFirst => 'Jij bent nummer 1!';

  @override
  String weeklyMyBest(String time) {
    return 'Mijn beste tijd deze week $time';
  }

  @override
  String get weeklySending => 'Verzenden — wordt voltooid zodra je online bent';

  @override
  String get weeklyRank1 => 'Nummer 1 deze week!';

  @override
  String get weeklyHintExcluded =>
      'Hint gebruikt — niet in de ranglijst deze week';

  @override
  String get weeklyLastWeek => 'Puzzel van vorige week — niet geregistreerd';

  @override
  String get rankingExcluded => 'Niet gerangschikt';

  @override
  String get anonymous => 'Anoniem';

  @override
  String get weeklyReport => 'Bijnaam melden';

  @override
  String get nickname => 'Bijnaam';

  @override
  String get nicknameSet => 'Bijnaam instellen';

  @override
  String get nicknameChange => 'Wijzigen';

  @override
  String get nicknameHelper => 'Zichtbaar op de ranglijst';

  @override
  String get nicknameTooShort => 'Gebruik minstens 2 tekens';

  @override
  String get nicknameInvalid => 'Alleen letters, cijfers, spaties en _';

  @override
  String get nicknameBanned => 'Deze bijnaam is niet toegestaan';

  @override
  String get save => 'Opslaan';

  @override
  String get worldTitle => 'Wereldchallenge';

  @override
  String get worldCardSub =>
      'Kies een stad en ga voor de nummer 1 van de maand';

  @override
  String worldChampCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nr. 1 in $count steden',
      one: 'Nr. 1 in $count stad',
    );
    return '$_temp0';
  }

  @override
  String worldMonth(String month) {
    return 'Challenge van $month';
  }

  @override
  String get worldSearchHint => 'Zoek steden of landen';

  @override
  String get worldSearchEmpty => 'Geen stad gevonden';

  @override
  String get worldMapHint => 'Verschuif de kaart en tik op een stad';

  @override
  String get worldLegendOpen => 'Open';

  @override
  String get worldLegendPlayed => 'Gespeeld';

  @override
  String get worldLegendChamp => 'Mijn nr. 1';

  @override
  String get worldLoadFailed => 'Kan de kaart niet laden';

  @override
  String get cityRule =>
      'Per stad en moeilijkheid is je eerste poging van de maand gratis. Voor een nieuwe poging heb je een ticket nodig.';

  @override
  String get cityLoadFailed => 'Kan de toptijden niet laden';

  @override
  String get cityChallenge => 'Uitdagen!';

  @override
  String get cityRetry => 'Opnieuw';

  @override
  String cityRetryPrice(String price) {
    return 'Opnieuw $price';
  }

  @override
  String get cityUseTicket => 'Ticket gebruiken';

  @override
  String cityTickets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tickets',
      one: '$count ticket',
    );
    return '$_temp0';
  }

  @override
  String get cityResume => 'Hervatten';

  @override
  String cityMyTime(String time) {
    return 'Mijn tijd $time';
  }

  @override
  String get cityMyFailed => 'Challenge mislukt';

  @override
  String get cityMyEnded => 'Geëindigd zonder tijd';

  @override
  String get cityOnlineRequired =>
      'Voor een challenge heb je een internetverbinding nodig';

  @override
  String get cityStartFailed =>
      'Kan de challenge niet starten. Probeer het later opnieuw';

  @override
  String get cityWarnTitle => 'Challenge starten?';

  @override
  String get cityWarnNoPause =>
      'Na de start kun je niet pauzeren. De tijd loopt door, ook als je de app verlaat.';

  @override
  String cityWarnRules(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: 'Geen hints. De challenge stopt na $max fouten.',
      one: 'Geen hints. De challenge stopt na $max fout.',
    );
    return '$_temp0';
  }

  @override
  String get cityWarnReady => 'Begin als je het in één keer kunt afmaken';

  @override
  String cityChip(String city) {
    return 'Challenge $city';
  }

  @override
  String get cityLeaveTitle => 'Challenge verlaten?';

  @override
  String get cityLeaveBody =>
      'De tijd loopt door. Je kunt verdergaan via het spel in uitvoering op het startscherm.';

  @override
  String get cityLeave => 'Verlaten';

  @override
  String cityResultChampion(String city) {
    return 'Nr. 1 in $city deze maand!';
  }

  @override
  String cityResultNotChampion(String nick, String time) {
    return 'Nr. 1: $nick · $time';
  }

  @override
  String get citySending => 'Tijd wordt gecontroleerd…';

  @override
  String get cityRejected =>
      'Je tijd kon niet worden bevestigd en is niet geregistreerd';

  @override
  String get citySendFailed =>
      'Verbinding verbroken, je tijd is niet verzonden';

  @override
  String get cityBackToMap => 'Andere stad uitdagen';

  @override
  String get worldRandomCity => 'Willekeurige stad';
}
