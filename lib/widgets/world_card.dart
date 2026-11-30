import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../services/city/city_board.dart';
import '../services/city/city_service.dart';
import '../services/world/map_art.dart';
import '../theme/app_theme.dart';

/// 랜드마크 세 개를 겹친 작은 그림 (그림을 못 읽으면 지구 아이콘).
class _Landmarks extends StatelessWidget {
  const _Landmarks();

  @override
  Widget build(BuildContext context) {
    Widget lm(String name, double size) => Image.asset(
      MapArt.asset(name),
      width: size,
      height: size,
      errorBuilder: (_, _, _) => const SizedBox.shrink(),
    );
    return Container(
      width: 64,
      height: 56,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF9ED9F9), Color(0xFF5FA8E8)],
        ),
        borderRadius: BorderRadius.circular(14),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          const Center(
            child: Icon(
              Icons.public_rounded,
              color: Color(0x66FFFFFF),
              size: 40,
            ),
          ),
          Positioned(left: -2, bottom: 2, child: lm('lm_eiffel', 34)),
          Positioned(right: -2, bottom: 2, child: lm('lm_liberty', 34)),
          Positioned(bottom: 0, child: lm('lm_sungnyemun', 36)),
        ],
      ),
    );
  }
}

/// 홈의 세계 도전 카드. 로컬 데이터만 쓴다 (네트워크 없음).
class WorldCard extends StatelessWidget {
  const WorldCard({super.key, required this.service, required this.onTap});

  final CityService service;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final l10n = context.l10n;
    return ValueListenableBuilder<int>(
      valueListenable: service.store.changes,
      builder: (context, _, _) {
        final champs = {
          for (final id in service.store.mineIn(service.month))
            ?CityBoard.parse(id)?.cityId,
        }.length;
        return Material(
          color: Colors.transparent,
          child: Ink(
            decoration: AppTheme.card().copyWith(
              border: Border.all(color: AppTheme.primaryTintPressed),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(AppTheme.cardRadius),
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const _Landmarks(),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l10n.worldTitle, style: text.titleMedium),
                          const SizedBox(height: 2),
                          Text(
                            champs > 0
                                ? l10n.worldChampCount(champs)
                                : l10n.worldCardSub,
                            style: text.bodySmall?.copyWith(
                              color: champs > 0
                                  ? const Color(0xFFB86E00)
                                  : null,
                              fontWeight: champs > 0 ? FontWeight.w600 : null,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.arrow_forward_rounded,
                      color: AppTheme.primary,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
