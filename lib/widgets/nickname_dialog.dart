import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app_deps.dart';
import '../l10n/l10n.dart';
import '../services/weekly/nickname.dart';
import '../services/weekly/weekly_service.dart';

/// 닉네임 저장. 통과하면 null.
typedef NicknameSaver = Future<NicknameError?> Function(String raw);

/// 공개 닉네임 입력. 수정할 때는 기존 값을 미리 채운다.
class NicknameDialog extends StatefulWidget {
  const NicknameDialog({super.key, required this.initial, required this.save});

  final String? initial;
  final NicknameSaver save;

  /// 저장에 성공하면 닫힌다. 에러가 나면 닫지 않고 문구를 보여 준다.
  /// 주간 대결 기록에 반영한 뒤 도시 도전 1등 기록에도 반영한다.
  static Future<void> showAndSave(
    BuildContext context,
    WeeklyService service,
  ) => _show(context, service.store.nick, (raw) async {
    final err = await service.setNickname(raw);
    if (err == null && context.mounted) _syncCity(context, raw);
    return err;
  });

  /// 주간 대결이 없어도(도시 도전만 있을 때) 쓸 수 있는 닉네임 편집.
  static Future<void> edit(BuildContext context) {
    final deps = context.read<AppDeps>();
    final weekly = deps.weekly;
    if (weekly != null) return showAndSave(context, weekly);
    return _show(context, deps.nickStore.nick, (raw) async {
      final err = Nickname.validate(raw);
      if (err != null) return err;
      await deps.nickStore.setNick(Nickname.normalize(raw));
      if (context.mounted) _syncCity(context, raw);
      return null;
    });
  }

  static void _syncCity(BuildContext context, String raw) {
    final city = context.read<AppDeps>().city;
    if (city != null) unawaited(city.syncNick(Nickname.normalize(raw)));
  }

  static Future<void> _show(
    BuildContext context,
    String? initial,
    NicknameSaver save,
  ) => showDialog<void>(
    context: context,
    builder: (_) => NicknameDialog(initial: initial, save: save),
  );

  @override
  State<NicknameDialog> createState() => _NicknameDialogState();
}

class _NicknameDialogState extends State<NicknameDialog> {
  late final _text = TextEditingController(text: widget.initial);
  NicknameError? _error;
  bool _saving = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);
    final err = await widget.save(_text.text);
    if (!mounted) return;
    if (err == null) {
      Navigator.pop(context);
      return;
    }
    setState(() {
      _saving = false;
      _error = err;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final errorText = switch (_error) {
      null => null,
      NicknameError.tooShort => l10n.nicknameTooShort,
      // 12자는 maxLength 가 막는다. 남는 경우는 결합 문자 남용(UTF-16 초과)이다.
      NicknameError.tooLong ||
      NicknameError.invalidChars => l10n.nicknameInvalid,
      NicknameError.banned => l10n.nicknameBanned,
    };
    return AlertDialog(
      title: Text(l10n.nickname),
      content: TextField(
        controller: _text,
        maxLength: Nickname.maxLength,
        autofocus: true,
        textInputAction: TextInputAction.done,
        onSubmitted: (_) => _save(),
        onChanged: (_) {
          if (_error != null) setState(() => _error = null);
        },
        decoration: InputDecoration(
          helperText: l10n.nicknameHelper,
          errorText: errorText,
          errorMaxLines: 2,
          helperMaxLines: 2,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(onPressed: _saving ? null : _save, child: Text(l10n.save)),
      ],
    );
  }
}
