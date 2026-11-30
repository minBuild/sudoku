// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => 'World Sudoku';

  @override
  String get tagline => '沉静专注，给大脑每日的休憩';

  @override
  String get newGame => '新游戏';

  @override
  String get records => '记录';

  @override
  String get settings => '设置';

  @override
  String get continueTitle => '进行中的游戏';

  @override
  String continueDetail(double progress, String time) {
    final intl.NumberFormat progressNumberFormat =
        intl.NumberFormat.percentPattern(localeName);
    final String progressString = progressNumberFormat.format(progress);

    return '已完成 $progressString · 用时 $time';
  }

  @override
  String get overwriteTitle => '开始新游戏？';

  @override
  String get overwriteBody => '进行中的游戏将会丢失。';

  @override
  String get saveIncompatible => '旧版本保存的游戏无法继续，已将其删除。';

  @override
  String get cancel => '取消';

  @override
  String get removeAds => '去除广告';

  @override
  String removeAdsWithPrice(String price) {
    return '去除广告 $price';
  }

  @override
  String get removeAdsDesc => '一次购买，永久无广告';

  @override
  String get removeAdsLongDesc => '只需一次购买即可永久去除所有广告，全心投入解题。';

  @override
  String get adsRemoved => '已去除广告';

  @override
  String get purchasePending => '处理中';

  @override
  String get storeUnavailable => '无法连接到商店';

  @override
  String get restorePurchases => '恢复购买';

  @override
  String get restoreRequested => '正在查询购买记录';

  @override
  String get purchaseFailed => '未能完成付款，请稍后重试';

  @override
  String get restoreFailed => '恢复购买失败，请稍后重试';

  @override
  String get restoreNone => '没有可恢复的购买';

  @override
  String get resultRemoveAdsLine => '想要无广告畅玩吗？';

  @override
  String get chooseDifficulty => '选择难度';

  @override
  String difficultyRule(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: '出错 $max 次即游戏结束 · 撤销不会减少错误次数',
    );
    return '$_temp0';
  }

  @override
  String get preparing => '即将开始';

  @override
  String get preparingSub => '正在生成新的谜题…';

  @override
  String get puzzleFailed => '无法生成谜题，请重试';

  @override
  String get back => '返回';

  @override
  String get more => '更多';

  @override
  String get restartSame => '重玩本题';

  @override
  String get restartConfirmTitle => '要从头重玩本题吗？';

  @override
  String get restartConfirmBody => '已填数字、用时和错误次数都将重置。';

  @override
  String get instantCheck => '即时检查';

  @override
  String mistakes(int count, int max) {
    return '错误 $count/$max';
  }

  @override
  String get undo => '撤销';

  @override
  String get erase => '擦除';

  @override
  String get memo => '笔记';

  @override
  String get memoOn => '笔记 开';

  @override
  String get mistakeKept => '撤销不会减少错误次数';

  @override
  String cellEmpty(int row, int column) {
    return '第 $row 行第 $column 列，空';
  }

  @override
  String cellValue(int row, int column, int value) {
    return '第 $row 行第 $column 列，$value';
  }

  @override
  String remainingLabel(int number, int count) {
    return '$number，剩余 $count 个';
  }

  @override
  String get cleared => '完成！';

  @override
  String get gameOver => '游戏结束';

  @override
  String clearedSub(String difficulty) {
    return '你已成功完成$difficulty难度';
  }

  @override
  String gameOverSub(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: '已出错 $max 次',
    );
    return '$_temp0';
  }

  @override
  String get newBest => '🏆 新纪录';

  @override
  String get time => '用时';

  @override
  String get mistakeCount => '错误';

  @override
  String mistakeTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 次',
    );
    return '$_temp0';
  }

  @override
  String get difficulty => '难度';

  @override
  String get home => '返回首页';

  @override
  String get all => '全部';

  @override
  String get bestRecords => '最佳纪录';

  @override
  String get bestRecordsSub => '各难度最快完成时间';

  @override
  String recentRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '最近记录（$count）',
    );
    return '$_temp0';
  }

  @override
  String get noRecords => '暂无记录';

  @override
  String get noRecordsSub => '完成谜题后会记录在这里';

  @override
  String get clearTime => '完成用时';

  @override
  String get checkOff => '未检查';

  @override
  String recordMistakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '错误 $count 次',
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
  String get clearAll => '全部删除';

  @override
  String get clearAllTitle => '要删除所有记录吗？';

  @override
  String get clearAllBody => '删除的记录无法恢复。';

  @override
  String get delete => '删除';

  @override
  String get instantCheckDefault => '默认开启即时检查';

  @override
  String get instantCheckDesc => '输入错误时立即提示';

  @override
  String get soundEffects => '音效';

  @override
  String get soundEffectsDesc => '输入、出错和完成的提示音';

  @override
  String get privacyOptions => '隐私选项';

  @override
  String get privacyOptionsDesc => '查看或更改广告同意设置';

  @override
  String get privacyPolicy => '隐私政策';

  @override
  String get openLinkFailed => '无法打开链接';

  @override
  String get appVersion => '应用版本';

  @override
  String get footer => 'World Sudoku';

  @override
  String get difficultyEasy => '简单';

  @override
  String get difficultyNormal => '普通';

  @override
  String get difficultyHard => '困难';

  @override
  String get difficultyExpert => '专家';

  @override
  String get difficultyHell => '地狱';

  @override
  String get hint => '提示';

  @override
  String get hintUse => '使用提示';

  @override
  String get hintRankingWarn => '使用提示后，本局将不计入本周排行榜';

  @override
  String get rewardHintTitle => '看广告获得提示';

  @override
  String get rewardHintBody => '完整观看一段简短广告即可获得 1 次提示。免费提示明天会恢复为 3 次。';

  @override
  String get rewardContinueBody => '完整观看一段简短广告即可将失误次数清零并继续游戏。';

  @override
  String get watchAd => '看广告';

  @override
  String get adLoading => '正在加载广告…';

  @override
  String get adUnavailable => '暂时无法加载广告';

  @override
  String get adNotCompleted => '需完整观看广告才能获得奖励';

  @override
  String get continueAfterFail => '继续挑战';

  @override
  String get continueWithAd => '看广告继续挑战';

  @override
  String get weeklyTitle => '每周挑战';

  @override
  String weeklyWeekLabel(int week) {
    return '第$week周';
  }

  @override
  String weeklyEndsAt(String date) {
    return '截至 $date';
  }

  @override
  String get weeklyRule => '仅记录未使用提示的通关成绩';

  @override
  String weeklyClearedCount(int done, int total) {
    return '已通关 $done/$total';
  }

  @override
  String get weeklyChallenge => '挑战';

  @override
  String get weeklyRetry => '再次挑战';

  @override
  String get weeklyNotPlayed => '尚未挑战';

  @override
  String get weeklyInProgress => '进行中';

  @override
  String get weeklyNoLeader => '暂无第一名';

  @override
  String get weeklyLoadFailed => '无法加载排名';

  @override
  String get retry => '重试';

  @override
  String get weeklyYouAreFirst => '你是第一名！';

  @override
  String weeklyMyBest(String time) {
    return '本周我的最佳 $time';
  }

  @override
  String get weeklySending => '正在发送记录 — 联网后将自动完成';

  @override
  String get weeklyRank1 => '本周第一名！';

  @override
  String get weeklyHintExcluded => '已使用提示，不计入本周排名';

  @override
  String get weeklyLastWeek => '上周的谜题，不计入记录';

  @override
  String get rankingExcluded => '不计排名';

  @override
  String get anonymous => '匿名';

  @override
  String get weeklyReport => '举报不当昵称';

  @override
  String get nickname => '昵称';

  @override
  String get nicknameSet => '设置昵称';

  @override
  String get nicknameChange => '更改';

  @override
  String get nicknameHelper => '将在排行榜上公开';

  @override
  String get nicknameTooShort => '请输入至少 2 个字符';

  @override
  String get nicknameInvalid => '仅可使用字母、数字、空格和 _';

  @override
  String get nicknameBanned => '此昵称无法使用';

  @override
  String get save => '保存';

  @override
  String get worldTitle => '世界挑战';

  @override
  String get worldCardSub => '选择城市，冲击本月第一';

  @override
  String worldChampCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '在$count座城市排名第一',
    );
    return '$_temp0';
  }

  @override
  String worldMonth(String month) {
    return '$month挑战';
  }

  @override
  String get worldSearchHint => '搜索城市或国家';

  @override
  String get worldSearchEmpty => '没有匹配的城市';

  @override
  String get worldMapHint => '移动地图并点按城市';

  @override
  String get worldLegendOpen => '可挑战';

  @override
  String get worldLegendPlayed => '已挑战';

  @override
  String get worldLegendChamp => '我是第一';

  @override
  String get worldLoadFailed => '无法加载地图';

  @override
  String get cityRule => '每个城市和难度本月首次挑战免费，再次挑战需要重试券';

  @override
  String get cityLoadFailed => '无法加载第一名记录';

  @override
  String get cityChallenge => '挑战！';

  @override
  String get cityRetry => '再次挑战';

  @override
  String cityRetryPrice(String price) {
    return '再次挑战 $price';
  }

  @override
  String get cityUseTicket => '使用重试券';

  @override
  String cityTickets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '重试券 $count 张',
    );
    return '$_temp0';
  }

  @override
  String get cityResume => '继续';

  @override
  String cityMyTime(String time) {
    return '我的成绩 $time';
  }

  @override
  String get cityMyFailed => '挑战失败';

  @override
  String get cityMyEnded => '未留下成绩';

  @override
  String get cityOnlineRequired => '挑战需要联网';

  @override
  String get cityStartFailed => '无法开始挑战，请稍后再试';

  @override
  String get cityWarnTitle => '开始挑战？';

  @override
  String get cityWarnNoPause => '开始后无法暂停。即使离开应用，时间也会继续计算。';

  @override
  String cityWarnRules(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: '不能使用提示，出错 $max 次挑战即结束。',
    );
    return '$_temp0';
  }

  @override
  String get cityWarnReady => '请在能一口气完成时开始';

  @override
  String cityChip(String city) {
    return '$city挑战';
  }

  @override
  String get cityLeaveTitle => '要离开挑战吗？';

  @override
  String get cityLeaveBody => '时间会继续计算。可从主页的进行中游戏继续。';

  @override
  String get cityLeave => '离开';

  @override
  String cityResultChampion(String city) {
    return '本月$city第一！';
  }

  @override
  String cityResultNotChampion(String nick, String time) {
    return '第一名 $nick · $time';
  }

  @override
  String get citySending => '正在确认成绩…';

  @override
  String get cityRejected => '成绩无法验证，未被记录';

  @override
  String get citySendFailed => '连接中断，成绩未能发送';

  @override
  String get cityBackToMap => '挑战其他城市';

  @override
  String get worldRandomCity => '随机城市';
}

/// The translations for Chinese, using the Han script (`zh_Hant`).
class AppLocalizationsZhHant extends AppLocalizationsZh {
  AppLocalizationsZhHant() : super('zh_Hant');

  @override
  String get appTitle => 'World Sudoku';

  @override
  String get tagline => '沉靜專注，給大腦每天的休憩';

  @override
  String get newGame => '新遊戲';

  @override
  String get records => '紀錄';

  @override
  String get settings => '設定';

  @override
  String get continueTitle => '進行中的遊戲';

  @override
  String continueDetail(double progress, String time) {
    final intl.NumberFormat progressNumberFormat =
        intl.NumberFormat.percentPattern(localeName);
    final String progressString = progressNumberFormat.format(progress);

    return '已完成 $progressString · 經過 $time';
  }

  @override
  String get overwriteTitle => '要開始新遊戲嗎？';

  @override
  String get overwriteBody => '進行中的遊戲將會遺失。';

  @override
  String get saveIncompatible => '舊版本儲存的遊戲無法繼續，已將其刪除。';

  @override
  String get cancel => '取消';

  @override
  String get removeAds => '移除廣告';

  @override
  String removeAdsWithPrice(String price) {
    return '移除廣告 $price';
  }

  @override
  String get removeAdsDesc => '一次購買，永久無廣告';

  @override
  String get removeAdsLongDesc => '只要購買一次即可永久移除所有廣告，全心投入解題。';

  @override
  String get adsRemoved => '已移除廣告';

  @override
  String get purchasePending => '處理中';

  @override
  String get storeUnavailable => '無法連線至商店';

  @override
  String get restorePurchases => '恢復購買';

  @override
  String get restoreRequested => '正在查詢購買紀錄';

  @override
  String get purchaseFailed => '未能完成付款，請稍後再試';

  @override
  String get restoreFailed => '無法恢復購買，請稍後再試';

  @override
  String get restoreNone => '沒有可恢復的購買項目';

  @override
  String get resultRemoveAdsLine => '想要無廣告暢玩嗎？';

  @override
  String get chooseDifficulty => '選擇難度';

  @override
  String difficultyRule(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: '錯誤 $max 次即遊戲結束 · 復原不會減少錯誤次數',
    );
    return '$_temp0';
  }

  @override
  String get preparing => '即將開始';

  @override
  String get preparingSub => '正在產生新的謎題…';

  @override
  String get puzzleFailed => '無法產生謎題，請再試一次';

  @override
  String get back => '返回';

  @override
  String get more => '更多';

  @override
  String get restartSame => '重玩此題';

  @override
  String get restartConfirmTitle => '要從頭重玩此題嗎？';

  @override
  String get restartConfirmBody => '已填數字、時間和錯誤次數都會重設。';

  @override
  String get instantCheck => '即時檢查';

  @override
  String mistakes(int count, int max) {
    return '錯誤 $count/$max';
  }

  @override
  String get undo => '復原';

  @override
  String get erase => '清除';

  @override
  String get memo => '筆記';

  @override
  String get memoOn => '筆記 開';

  @override
  String get mistakeKept => '復原不會減少錯誤次數';

  @override
  String cellEmpty(int row, int column) {
    return '第 $row 列第 $column 欄，空白';
  }

  @override
  String cellValue(int row, int column, int value) {
    return '第 $row 列第 $column 欄，$value';
  }

  @override
  String remainingLabel(int number, int count) {
    return '$number，剩下 $count 個';
  }

  @override
  String get cleared => '完成！';

  @override
  String get gameOver => '遊戲結束';

  @override
  String clearedSub(String difficulty) {
    return '你已成功完成$difficulty難度';
  }

  @override
  String gameOverSub(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: '已錯誤 $max 次',
    );
    return '$_temp0';
  }

  @override
  String get newBest => '🏆 新紀錄';

  @override
  String get time => '時間';

  @override
  String get mistakeCount => '錯誤';

  @override
  String mistakeTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 次',
    );
    return '$_temp0';
  }

  @override
  String get difficulty => '難度';

  @override
  String get home => '回到首頁';

  @override
  String get all => '全部';

  @override
  String get bestRecords => '最佳紀錄';

  @override
  String get bestRecordsSub => '各難度最快完成時間';

  @override
  String recentRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '最近紀錄（$count）',
    );
    return '$_temp0';
  }

  @override
  String get noRecords => '尚無紀錄';

  @override
  String get noRecordsSub => '完成謎題後會記錄在這裡';

  @override
  String get clearTime => '完成時間';

  @override
  String get checkOff => '未檢查';

  @override
  String recordMistakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '錯誤 $count 次',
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
  String get clearAll => '全部刪除';

  @override
  String get clearAllTitle => '要刪除所有紀錄嗎？';

  @override
  String get clearAllBody => '刪除的紀錄無法復原。';

  @override
  String get delete => '刪除';

  @override
  String get instantCheckDefault => '預設開啟即時檢查';

  @override
  String get instantCheckDesc => '輸入錯誤時立即顯示';

  @override
  String get soundEffects => '音效';

  @override
  String get soundEffectsDesc => '輸入、出錯和完成的提示音';

  @override
  String get privacyOptions => '隱私權選項';

  @override
  String get privacyOptionsDesc => '查看或變更廣告同意設定';

  @override
  String get privacyPolicy => '隱私權政策';

  @override
  String get openLinkFailed => '無法開啟連結';

  @override
  String get appVersion => '應用程式版本';

  @override
  String get footer => 'World Sudoku';

  @override
  String get difficultyEasy => '簡單';

  @override
  String get difficultyNormal => '普通';

  @override
  String get difficultyHard => '困難';

  @override
  String get difficultyExpert => '專家';

  @override
  String get difficultyHell => '地獄';

  @override
  String get hint => '提示';

  @override
  String get hintUse => '使用提示';

  @override
  String get hintRankingWarn => '使用提示後，本局將不列入本週排行榜';

  @override
  String get rewardHintTitle => '看廣告領取提示';

  @override
  String get rewardHintBody => '完整觀看一段簡短廣告即可獲得 1 次提示。免費提示明天會恢復為 3 次。';

  @override
  String get rewardContinueBody => '完整觀看一段簡短廣告即可將失誤次數歸零並繼續遊戲。';

  @override
  String get watchAd => '看廣告';

  @override
  String get adLoading => '正在載入廣告…';

  @override
  String get adUnavailable => '目前無法載入廣告';

  @override
  String get adNotCompleted => '需完整觀看廣告才能獲得獎勵';

  @override
  String get continueAfterFail => '繼續挑戰';

  @override
  String get continueWithAd => '看廣告繼續挑戰';

  @override
  String get weeklyTitle => '每週挑戰';

  @override
  String weeklyWeekLabel(int week) {
    return '第$week週';
  }

  @override
  String weeklyEndsAt(String date) {
    return '截至 $date';
  }

  @override
  String get weeklyRule => '僅記錄未使用提示的過關成績';

  @override
  String weeklyClearedCount(int done, int total) {
    return '已過關 $done/$total';
  }

  @override
  String get weeklyChallenge => '挑戰';

  @override
  String get weeklyRetry => '再次挑戰';

  @override
  String get weeklyNotPlayed => '尚未挑戰';

  @override
  String get weeklyInProgress => '進行中';

  @override
  String get weeklyNoLeader => '尚無第一名';

  @override
  String get weeklyLoadFailed => '無法載入排名';

  @override
  String get retry => '重試';

  @override
  String get weeklyYouAreFirst => '你是第一名！';

  @override
  String weeklyMyBest(String time) {
    return '本週我的最佳 $time';
  }

  @override
  String get weeklySending => '正在傳送紀錄 — 連線後將自動完成';

  @override
  String get weeklyRank1 => '本週第一名！';

  @override
  String get weeklyHintExcluded => '已使用提示，不列入本週排名';

  @override
  String get weeklyLastWeek => '上週的謎題，不列入紀錄';

  @override
  String get rankingExcluded => '不列入排名';

  @override
  String get anonymous => '匿名';

  @override
  String get weeklyReport => '檢舉不當暱稱';

  @override
  String get nickname => '暱稱';

  @override
  String get nicknameSet => '設定暱稱';

  @override
  String get nicknameChange => '變更';

  @override
  String get nicknameHelper => '將公開於排行榜';

  @override
  String get nicknameTooShort => '請輸入至少 2 個字元';

  @override
  String get nicknameInvalid => '僅可使用字母、數字、空格和 _';

  @override
  String get nicknameBanned => '此暱稱無法使用';

  @override
  String get save => '儲存';

  @override
  String get worldTitle => '世界挑戰';

  @override
  String get worldCardSub => '選擇城市，衝刺本月第一';

  @override
  String worldChampCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '在 $count 座城市奪冠',
    );
    return '$_temp0';
  }

  @override
  String worldMonth(String month) {
    return '$month挑戰';
  }

  @override
  String get worldSearchHint => '搜尋城市或國家';

  @override
  String get worldSearchEmpty => '找不到相符的城市';

  @override
  String get worldMapHint => '移動地圖並點選城市';

  @override
  String get worldLegendOpen => '可挑戰';

  @override
  String get worldLegendPlayed => '已挑戰';

  @override
  String get worldLegendChamp => '我奪冠';

  @override
  String get worldLoadFailed => '無法載入地圖';

  @override
  String get cityRule => '每個城市與難度本月首次挑戰免費，再次挑戰需要重試券';

  @override
  String get cityLoadFailed => '無法載入第一名紀錄';

  @override
  String get cityChallenge => '挑戰！';

  @override
  String get cityRetry => '再次挑戰';

  @override
  String cityRetryPrice(String price) {
    return '再次挑戰 $price';
  }

  @override
  String get cityUseTicket => '使用重試券';

  @override
  String cityTickets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '重試券 $count 張',
    );
    return '$_temp0';
  }

  @override
  String get cityResume => '繼續';

  @override
  String cityMyTime(String time) {
    return '我的紀錄 $time';
  }

  @override
  String get cityMyFailed => '挑戰失敗';

  @override
  String get cityMyEnded => '未留下紀錄';

  @override
  String get cityOnlineRequired => '挑戰需要連上網路';

  @override
  String get cityStartFailed => '無法開始挑戰，請稍後再試';

  @override
  String get cityWarnTitle => '開始挑戰？';

  @override
  String get cityWarnNoPause => '開始後無法暫停。即使離開應用程式，時間仍會繼續計算。';

  @override
  String cityWarnRules(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: '不能使用提示，錯誤 $max 次挑戰即結束。',
    );
    return '$_temp0';
  }

  @override
  String get cityWarnReady => '請在能一次完成時開始';

  @override
  String cityChip(String city) {
    return '$city挑戰';
  }

  @override
  String get cityLeaveTitle => '要離開挑戰嗎？';

  @override
  String get cityLeaveBody => '時間會繼續計算。可從首頁的進行中遊戲繼續。';

  @override
  String get cityLeave => '離開';

  @override
  String cityResultChampion(String city) {
    return '本月$city第一名！';
  }

  @override
  String cityResultNotChampion(String nick, String time) {
    return '冠軍 $nick · $time';
  }

  @override
  String get citySending => '正在確認紀錄…';

  @override
  String get cityRejected => '無法驗證紀錄，未予登錄';

  @override
  String get citySendFailed => '連線中斷，無法傳送紀錄';

  @override
  String get cityBackToMap => '挑戰其他城市';

  @override
  String get worldRandomCity => '隨機城市';
}
