import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app_deps.dart';
import '../firebase_options.dart';
import '../l10n/l10n.dart';
import '../services/city/city_board.dart';
import '../services/city/city_service.dart';
import '../services/world/map_art.dart';
import '../services/world/world_data.dart';
import '../theme/app_theme.dart';
import '../widgets/world/city_sheet.dart';
import '../widgets/world/world_map.dart';

/// 세계 도전: 지도에서 도시를 골라 이번 달 1등에 도전한다. 위치 정보는 받지 않는다.
class WorldScreen extends StatefulWidget {
  const WorldScreen({super.key, required this.service});

  static const routeName = '/world';

  final CityService service;

  static Route<void> route(CityService service) => MaterialPageRoute<void>(
    settings: const RouteSettings(name: routeName),
    builder: (_) => WorldScreen(service: service),
  );

  @override
  State<WorldScreen> createState() => _WorldScreenState();
}

class _WorldScreenState extends State<WorldScreen> {
  final _focus = WorldMapController();
  late final AppDeps _deps = context.read<AppDeps>();
  String? _selected;
  bool _loadFailed = false;

  @override
  void initState() {
    super.initState();
    _deps.world.load().catchError((Object e) {
      debugPrint('WorldScreen: 지도 데이터를 읽지 못함 ($e)');
      if (mounted) setState(() => _loadFailed = true);
      throw e;
    }).ignore();
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  /// 기기 지역의 수도. 위치 권한이 아니라 언어·지역 설정만 본다.
  City? _homeCity(WorldData d) {
    final cc = WidgetsBinding.instance.platformDispatcher.locale.countryCode;
    if (cc == null) return null;
    for (final c in d.cities) {
      if (c.capital && d.countryOf(c)?.iso2 == cc) return c;
    }
    return null;
  }

  Future<void> _open(City c) async {
    setState(() => _selected = c.id);
    await CitySheet.show(context, city: c, service: widget.service);
  }

  final _random = Random();

  /// 아직 도전하지 않은 도시 중 하나로 날아가 시트를 연다 (다 했으면 아무 도시).
  Future<void> _randomCity(WorldData d) async {
    final played = widget.service.store.playedCities(widget.service.month);
    final fresh = d.cities.where((c) => !played.contains(c.id)).toList();
    final pool = fresh.isEmpty ? d.cities : fresh;
    final c = pool[_random.nextInt(pool.length)];
    _focus.focus(c, scale: 3);
    await Future<void>.delayed(const Duration(milliseconds: 480));
    if (mounted) await _open(c);
  }

  Future<void> _search(WorldData d, String lang) async {
    final c = await showSearch<City?>(
      context: context,
      delegate: _CitySearch(
        d,
        lang,
        hint: context.l10n.worldSearchHint,
        empty: context.l10n.worldSearchEmpty,
      ),
    );
    if (c == null || !mounted) return;
    _focus.focus(c, scale: 3);
    await _open(c);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lang = worldLang(l10n.localeName);
    return ValueListenableBuilder<WorldData?>(
      valueListenable: _deps.world.data,
      builder: (context, data, _) => Scaffold(
        appBar: AppBar(
          title: Text(l10n.worldTitle),
          actions: [
            if (data != null)
              IconButton(
                tooltip: l10n.worldSearchHint,
                onPressed: () => _search(data, lang),
                icon: const Icon(Icons.search_rounded),
              ),
          ],
        ),
        body: data == null
            ? Center(
                child: _loadFailed
                    ? Text(l10n.worldLoadFailed)
                    : const CircularProgressIndicator(),
              )
            : Stack(
                children: [
                  Positioned.fill(
                    child: ValueListenableBuilder<int>(
                      valueListenable: widget.service.store.changes,
                      builder: (context, _, _) {
                        final s = widget.service;
                        final month = s.month;
                        final champ = {
                          for (final id in s.store.mineIn(month))
                            ?CityBoard.parse(id)?.cityId,
                        };
                        final played = s.store.playedCities(month);
                        return WorldMap(
                          data: data,
                          lang: lang,
                          controller: _focus,
                          initial: _homeCity(data),
                          selected: _selected,
                          champ: champ,
                          played: played,
                          onCityTap: _open,
                        );
                      },
                    ),
                  ),
                  PositionedDirectional(
                    start: 12,
                    end: 12,
                    top: 12,
                    child: _InfoCard(service: widget.service),
                  ),
                  // 나침반: 장식이라 누를 수 없다.
                  PositionedDirectional(
                    start: 12,
                    bottom: 16,
                    child: IgnorePointer(
                      child: Opacity(
                        opacity: 0.92,
                        child: Image.asset(
                          MapArt.asset('compass'),
                          width: 64,
                          height: 64,
                          errorBuilder: (_, _, _) => const SizedBox.shrink(),
                        ),
                      ),
                    ),
                  ),
                  PositionedDirectional(
                    end: 16,
                    bottom: 20,
                    child: FloatingActionButton.extended(
                      heroTag: 'random-city',
                      backgroundColor: WorldMapColors.champ,
                      foregroundColor: Colors.white,
                      onPressed: () => _randomCity(data),
                      icon: const Icon(Icons.casino_rounded),
                      label: Text(l10n.worldRandomCity),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.service});

  final CityService service;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    Widget dot(Color c) => Container(
      width: 10,
      height: 10,
      decoration: BoxDecoration(
        color: c,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 1.5),
      ),
    );
    Widget sprite(String name, Color fallback) => Image.asset(
      MapArt.asset(name),
      width: 16,
      height: 16,
      errorBuilder: (_, _, _) => dot(fallback),
    );
    Widget legend(Widget mark, String s) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        mark,
        const SizedBox(width: 4),
        Text(s, style: text.bodySmall),
      ],
    );
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      decoration: AppTheme.card(
        color: AppTheme.surface.withValues(alpha: 0.94),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(cityMonthLine(context, service), style: text.titleMedium),
          const SizedBox(height: 2),
          Text(l10n.worldMapHint, style: text.bodySmall),
          const SizedBox(height: 6),
          Wrap(
            spacing: 12,
            runSpacing: 4,
            children: [
              legend(dot(WorldMapColors.city), l10n.worldLegendOpen),
              legend(
                sprite('flag', WorldMapColors.played),
                l10n.worldLegendPlayed,
              ),
              legend(
                sprite('crown', WorldMapColors.champ),
                l10n.worldLegendChamp,
              ),
            ],
          ),
          // Firebase 를 설정하기 전 디버그 빌드: 기록은 메모리에만 있다.
          if (kDebugMode && !firebaseConfigured)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                'DEV · local server (records reset on restart)',
                style: text.bodySmall?.copyWith(color: AppTheme.error),
              ),
            ),
        ],
      ),
    );
  }
}

class _CitySearch extends SearchDelegate<City?> {
  _CitySearch(this.data, this.lang, {required String hint, required this.empty})
    : super(searchFieldLabel: hint);

  final WorldData data;
  final String lang;
  final String empty;

  @override
  List<Widget> buildActions(BuildContext context) => [
    if (query.isNotEmpty)
      IconButton(
        tooltip: MaterialLocalizations.of(context).deleteButtonTooltip,
        onPressed: () => query = '',
        icon: const Icon(Icons.close_rounded),
      ),
  ];

  @override
  Widget buildLeading(BuildContext context) => IconButton(
    tooltip: MaterialLocalizations.of(context).backButtonTooltip,
    onPressed: () => close(context, null),
    icon: const Icon(Icons.arrow_back_rounded),
  );

  @override
  Widget buildResults(BuildContext context) => _list(context);

  @override
  Widget buildSuggestions(BuildContext context) => _list(context);

  Widget _list(BuildContext context) {
    final hits = data.search(query, lang);
    if (query.trim().isEmpty) return const SizedBox.shrink();
    if (hits.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(empty, textAlign: TextAlign.center),
        ),
      );
    }
    return ListView.builder(
      itemCount: hits.length,
      itemBuilder: (context, i) {
        final c = hits[i];
        final country = data.countryOf(c);
        return ListTile(
          leading: Text(
            country?.flag ?? '',
            style: const TextStyle(fontSize: 24),
          ),
          title: Text(c.name(lang)),
          subtitle: country == null ? null : Text(country.name(lang)),
          onTap: () => close(context, c),
        );
      },
    );
  }
}
