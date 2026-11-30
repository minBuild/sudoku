import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app_deps.dart';
import '../../flows/city_challenge_flow.dart';
import '../../l10n/difficulty_label.dart';
import '../../l10n/l10n.dart';
import '../../services/city/city_board.dart';
import '../../services/city/city_gateway.dart';
import '../../services/city/city_service.dart';
import '../../services/city/city_store.dart';
import '../../services/purchase/purchase_service.dart';
import '../../services/weekly/iso_week.dart';
import '../../services/weekly/leaderboard_gateway.dart';
import '../../services/world/map_art.dart';
import '../../services/world/world_data.dart';
import '../../theme/app_theme.dart';
import '../../theme/sudoku_colors.dart';
import '../../util/format.dart';
import '../nickname_dialog.dart';

/// 이번 주 도전 제목 (`49주차 · 12/7 (월) 오전 9:00까지`). 경계는 주간 대결과 같다.
String cityWeekLine(BuildContext context, CityService service) {
  final l10n = context.l10n;
  final week = isoWeekNumber(isoWeekKey(service.now));
  final end = formatWeekEnd(cityWeekEndUtc(service.week), l10n.localeName);
  return '${l10n.weeklyWeekLabel(week)} · ${l10n.weeklyEndsAt(end)}';
}

/// 도시 1개: 난이도별 1등(이번 주 기록이 없으면 지난 1등), 내 상태, 도전·재도전 버튼.
class CitySheet extends StatefulWidget {
  const CitySheet({super.key, required this.city, required this.service});

  final City city;
  final CityService service;

  static Future<void> show(
    BuildContext context, {
    required City city,
    required CityService service,
  }) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => CitySheet(city: city, service: service),
  );

  @override
  State<CitySheet> createState() => _CitySheetState();
}

class _CitySheetState extends State<CitySheet> {
  CityService get _s => widget.service;
  LbResult<Champions>? _result;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    final cached = _s.cachedChampions(widget.city.id);
    if (cached != null) _result = LbOk(cached);
    _load();
  }

  Future<void> _load({bool force = false}) async {
    setState(() => _loading = true);
    final r = await _s.champions(widget.city.id, force: force);
    if (!mounted) return;
    setState(() {
      _loading = false;
      _result = r;
    });
  }

  Future<void> _play(CityBoard b) async {
    final nav = Navigator.of(context);
    final outer = nav.context;
    nav.pop(); // 시트를 닫고 지도 위에서 판을 연다.
    await playCityBoard(outer, b);
  }

  @override
  Widget build(BuildContext context) {
    final deps = context.read<AppDeps>();
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final lang = worldLang(l10n.localeName);
    final data = deps.world.data.value;
    final country = data?.countryOf(widget.city);
    final saves = deps.saves;
    return ListenableBuilder(
      listenable: Listenable.merge([
        _s.store.changes,
        _s.tickets.tickets,
        deps.purchase.retryState,
        deps.nickStore.changes,
        ?saves?.meta,
      ]),
      builder: (context, _) {
        final r = _result;
        final champs = r is LbOk<Champions> ? r.value : null;
        final failed = r is LbFail<Champions> && !_loading;
        final tickets = _s.tickets.tickets.value;
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    if (MapArt.landmarks[widget.city.id] case final lm?) ...[
                      Image.asset(
                        MapArt.asset(lm),
                        width: 64,
                        height: 64,
                        errorBuilder: (_, _, _) => const SizedBox.shrink(),
                      ),
                      const SizedBox(width: 8),
                    ],
                    if (country != null && country.flag.isNotEmpty) ...[
                      Text(country.flag, style: const TextStyle(fontSize: 30)),
                      const SizedBox(width: 10),
                    ],
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.city.name(lang),
                            style: text.headlineMedium,
                          ),
                          if (country != null)
                            Text(country.name(lang), style: text.bodyMedium),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(cityWeekLine(context, _s), style: text.titleMedium),
                const SizedBox(height: 4),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 1),
                      child: Icon(
                        Icons.info_outline_rounded,
                        size: 16,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(child: Text(l10n.cityRule, style: text.bodySmall)),
                  ],
                ),
                if (tickets > 0) ...[
                  const SizedBox(height: 8),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Chip(
                      avatar: const Icon(
                        Icons.confirmation_number_outlined,
                        size: 18,
                        color: AppTheme.primary,
                      ),
                      label: Text(l10n.cityTickets(tickets)),
                    ),
                  ),
                ],
                SizedBox(
                  height: 3,
                  child: _loading
                      ? const LinearProgressIndicator(
                          backgroundColor: AppTheme.primaryTint,
                        )
                      : null,
                ),
                if (failed) ...[
                  const SizedBox(height: 8),
                  _FailedBanner(onRetry: () => _load(force: true)),
                ],
                const SizedBox(height: 12),
                for (final d in cityDifficulties) ...[
                  _DifficultyRow(
                    board: _s.board(widget.city.id, d),
                    champion: champs?[d],
                    week: _s.week,
                    loaded: champs != null,
                    myUid: _s.uid,
                    state: _s.store.stateOf(_s.board(widget.city.id, d).id),
                    inProgress:
                        saves?.meta.value?.cityBoard ==
                        _s.board(widget.city.id, d),
                    tickets: tickets,
                    retry: deps.purchase.retryState.value,
                    hasNick: deps.nickStore.nick != null,
                    onPlay: _play,
                    onBuyRetry: deps.purchase.buyRetry,
                    onSetNickname: () => NicknameDialog.edit(context),
                  ),
                  const SizedBox(height: 10),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _FailedBanner extends StatelessWidget {
  const _FailedBanner({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 4, 4, 4),
      decoration: BoxDecoration(
        color: const Color(0xFFFDE8E8),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.wifi_off_rounded, size: 18, color: AppTheme.error),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              l10n.cityLoadFailed,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: AppTheme.text),
            ),
          ),
          TextButton(onPressed: onRetry, child: Text(l10n.retry)),
        ],
      ),
    );
  }
}

class _DifficultyRow extends StatelessWidget {
  const _DifficultyRow({
    required this.board,
    required this.champion,
    required this.week,
    required this.loaded,
    required this.myUid,
    required this.state,
    required this.inProgress,
    required this.tickets,
    required this.retry,
    required this.hasNick,
    required this.onPlay,
    required this.onBuyRetry,
    required this.onSetNickname,
  });

  final CityBoard board;
  final ChampEntry? champion;

  /// 이번 주 키. 1등 기록이 이전 주 것이면 "지난 1등"으로 보여 준다.
  final String week;
  final bool loaded;
  final String? myUid;
  final CityBoardState state;
  final bool inProgress;
  final int tickets;
  final PurchaseUiState retry;
  final bool hasNick;
  final ValueChanged<CityBoard> onPlay;
  final VoidCallback onBuyRetry;
  final VoidCallback onSetNickname;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final warning = SudokuColors.of(context).warning;
    final c = champion;
    final isMe = c != null && myUid != null && c.uid == myUid;
    // 매주 초기화하지만 이번 주 기록이 나오기 전까지는 지난 1등을 보여 준다.
    final previous = c != null && c.isPrevious(week);

    final Widget champLine = c != null
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 좁은 화면에서도 닉네임·시간 줄이 넘치지 않도록 라벨은 따로 한 줄.
              if (previous)
                Text(
                  l10n.cityPrevChamp,
                  style: text.bodySmall?.copyWith(
                    color: AppTheme.textSecondary,
                  ),
                ),
              Row(
                children: [
                  Icon(
                    Icons.emoji_events,
                    size: 18,
                    color: previous ? AppTheme.textSecondary : warning,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      c.nick.isEmpty ? l10n.anonymous : c.nick,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    formatClockTenths(c.ms),
                    style: text.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      fontFeatures: AppTheme.tabular,
                    ),
                  ),
                ],
              ),
            ],
          )
        : Text(
            loaded ? l10n.weeklyNoLeader : '—',
            style: text.bodyMedium?.copyWith(color: AppTheme.textSecondary),
          );

    final best = state.bestMs;
    final mine = inProgress
        ? l10n.weeklyInProgress
        : switch (state.play) {
            CityPlay.solved when best != null => l10n.cityMyTime(
              formatClockTenths(best),
            ),
            CityPlay.failed => l10n.cityMyFailed,
            CityPlay.playing => l10n.cityMyEnded,
            _ => l10n.weeklyNotPlayed,
          };

    final Widget button;
    final tonal = FilledButton.styleFrom(
      backgroundColor: AppTheme.primaryTint,
      foregroundColor: AppTheme.primary,
    );
    Text label(String s) =>
        Text(s, maxLines: 1, overflow: TextOverflow.ellipsis);
    if (inProgress) {
      button = FilledButton(
        style: tonal,
        onPressed: () => onPlay(board),
        child: label(l10n.cityResume),
      );
    } else if (!state.used) {
      button = FilledButton(
        onPressed: () => onPlay(board),
        child: label(l10n.cityChallenge),
      );
    } else if (tickets > 0) {
      button = FilledButton(
        style: tonal,
        onPressed: () => onPlay(board),
        child: label(l10n.cityUseTicket),
      );
    } else {
      button = switch (retry) {
        PurchaseReady(:final price) => OutlinedButton(
          onPressed: onBuyRetry,
          child: label(l10n.cityRetryPrice(price)),
        ),
        PurchasePending() => OutlinedButton(
          onPressed: null,
          child: label(l10n.purchasePending),
        ),
        _ => OutlinedButton(onPressed: null, child: label(l10n.cityRetry)),
      };
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: AppTheme.card().copyWith(
        border: isMe
            ? Border.all(color: warning, width: 1.5)
            : Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(board.difficulty.label(l10n), style: text.titleMedium),
          const SizedBox(height: 6),
          champLine,
          if (isMe && !hasNick) ...[
            const SizedBox(height: 2),
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 4,
              children: [
                Text(
                  l10n.weeklyYouAreFirst,
                  style: text.bodyMedium?.copyWith(color: AppTheme.primary),
                ),
                TextButton(
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                  ),
                  onPressed: onSetNickname,
                  child: Text(l10n.nicknameSet),
                ),
              ],
            ),
          ],
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  mine,
                  style: text.bodySmall?.copyWith(
                    fontFeatures: AppTheme.tabular,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(child: button),
            ],
          ),
        ],
      ),
    );
  }
}
