import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app_deps.dart';
import '../controllers/sudoku_controller.dart';
import '../l10n/l10n.dart';
import '../screens/prepare_screen.dart';
import '../services/city/city_board.dart';
import '../services/game_save_store.dart';
import '../theme/app_theme.dart';
import '../widgets/overwrite_dialog.dart';
import 'game_launcher.dart';

/// 도전 시작 전 안내: 일시정지 없음, 힌트 없음, 첫 도전만 무료. true 면 시작.
Future<bool> confirmCityChallenge(BuildContext context) async {
  final l10n = context.l10n;
  final text = Theme.of(context).textTheme;
  Widget line(IconData icon, String s) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: AppTheme.primary),
        const SizedBox(width: 10),
        Expanded(child: Text(s, style: text.bodyMedium)),
      ],
    ),
  );
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(l10n.cityWarnTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            line(Icons.timer_outlined, l10n.cityWarnNoPause),
            line(
              Icons.block_rounded,
              l10n.cityWarnRules(SudokuController.maxWrong),
            ),
            line(Icons.looks_one_outlined, l10n.cityRule),
            const SizedBox(height: 4),
            Text(
              l10n.cityWarnReady,
              style: text.titleMedium?.copyWith(color: AppTheme.primary),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(l10n.cityChallenge),
        ),
      ],
    ),
  );
  return ok == true;
}

/// 보드를 연다: 진행 중이면 이어서, 아니면 안내 → (덮어쓰기 확인) → 준비 화면.
/// 무료 도전·재도전권 여부는 호출하는 쪽이 이미 확인했다. 서버가 시작을 받아야 판이 열린다.
Future<void> playCityBoard(BuildContext context, CityBoard board) async {
  final deps = context.read<AppDeps>();
  final saves = deps.saves;
  final meta = saves?.meta.value;
  if (meta?.cityBoard == board) {
    final r = saves!.load();
    if (r is LoadOk) {
      await Navigator.push(context, gameRoute(GameSeed.saved(r.game)));
      return;
    }
  }
  if (!await confirmCityChallenge(context) || !context.mounted) return;
  if (meta != null && meta.cityBoard != board) {
    if (!await confirmOverwrite(context) || !context.mounted) return;
  }
  await Navigator.push(
    context,
    MaterialPageRoute<void>(
      builder: (_) => PrepareScreen(difficulty: board.difficulty, city: board),
    ),
  );
}
