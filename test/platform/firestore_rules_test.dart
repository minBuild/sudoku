import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sudoku/models/difficulty.dart';
import 'package:sudoku/services/city/city_board.dart';
import 'package:sudoku/services/weekly/ranking_policy.dart';
import 'package:sudoku/services/weekly/weekly_board.dart';
import 'package:sudoku/services/world/world_data.dart';

/// firebase/firestore.rules 원본에 핵심 조건이 있는지, Dart 미러와 맞는지.
void main() {
  final rules = File('firebase/firestore.rules').readAsStringSync();

  test('본인 기록만, 더 빠를 때만, 삭제 금지', () {
    expect(rules, contains('match /weekly/{board}/entries/{uid}'));
    expect(rules, contains('allow read: if request.auth != null;'));
    expect(rules, contains('request.auth.uid == uid'));
    expect(rules, contains('request.resource.data.ms < resource.data.ms'));
    expect(rules, contains("affectedKeys().hasOnly(['nick', 'updatedAt'])"));
    expect(rules, contains('allow delete: if false;'));
    expect(rules, contains('d.hintUsed == false'));
    expect(rules, contains('d.updatedAt == request.time'));
  });

  test('ms·닉네임 상한이 RankingPolicy 와 같다', () {
    expect(rules, contains('d.ms >= ${RankingPolicy.minMs}'));
    expect(rules, contains('d.ms <= ${RankingPolicy.maxMs}'));
    expect(rules, contains('d.nick.size() <= ${RankingPolicy.maxServerNick}'));
  });

  test('보드 정규식이 WeeklyBoard.idRe 와 같은 샘플을 허용한다', () {
    final m = RegExp(r"board\.matches\('([^']+)'\)").firstMatch(rules);
    expect(m, isNotNull);
    final ruleRe = RegExp(m!.group(1)!);
    final samples = [
      for (final d in Difficulty.values) WeeklyBoard('2026-W44', d).id,
      '2027-W01_hell_g12',
      '2026-W44_nightmare_g1',
      '2026-W4_hard_g1',
      '2026-W44_hard',
      '2026-W44_hard_g1/x',
      'x2026-W44_hard_g1',
    ];
    for (final s in samples) {
      expect(ruleRe.hasMatch(s), WeeklyBoard.idRe.hasMatch(s), reason: s);
    }
  });

  group('도시 도전', () {
    RegExp ruleRe(String name) => RegExp(
      RegExp('$name\\.matches\\(\'([^\']+)\'\\)').firstMatch(rules)!.group(1)!,
    );

    test('하한·허용 오차·상한·닉네임 길이가 CityPolicy 와 같다', () {
      for (final MapEntry(key: d, value: ms) in CityPolicy.floorMs.entries) {
        expect(rules, contains("'${d.name}': $ms"), reason: d.name);
      }
      expect(rules, contains('e.ms + ${CityPolicy.toleranceMs}'));
      expect(rules, contains('e.ms <= ${CityPolicy.maxMs}'));
      expect(rules, contains('e.nick.size() <= ${CityPolicy.maxNick}'));
    });

    test('주 번호 식이 cityWeekKey 와 같다 (월요일 00:00 UTC 경계)', () {
      expect(
        rules,
        contains(
          'string(int(math.floor((t.toMillis() + $cityWeekOffsetMs) / $cityWeekMs)))',
        ),
      );
      expect(rules, contains('e.wk == weekOf(request.time)'));
    });

    test('매주 초기화: 지난주 1등은 바꾸고, 이번 주 1등은 더 빠를 때만', () {
      expect(
        rules,
        contains("resource.data[d].get('wk', '') != weekOf(request.time)"),
      );
      expect(
        rules,
        contains('request.resource.data[d].ms < resource.data[d].ms'),
      );
      expect(
        rules,
        contains("e.keys().hasOnly(['ms', 'nick', 'uid', 'att', 'at', 'wk'])"),
      );
      // 시작 기록은 기록의 주(wk)로 찾는다 = 이번 주 시작 기록만 인정.
      expect(
        rules,
        contains(
          "a/\$(e.wk + '_' + doc + '_' + d + '_' + string(e.att))).data.at",
        ),
      );
    });

    test('시작 기록은 본인만 만들고, 읽기·수정·삭제 금지. 1등은 삭제 금지', () {
      expect(rules, contains('match /cityStarts/{uid}/a/{attemptId}'));
      expect(rules, contains('allow read, update, delete: if false;'));
      expect(
        rules,
        contains("attemptId.split('_')[0] == weekOf(request.time)"),
      );
      expect(rules, contains('request.resource.data.at == request.time'));
      expect(rules, contains('match /cityChamps/{doc}'));
      expect(rules, contains('e.uid == request.auth.uid'));
      expect(RegExp(r'allow delete: if false;').allMatches(rules).length, 2);
    });

    test('규칙의 문서 ID 정규식이 앱이 만드는 ID 를 받는다', () {
      final champ = ruleRe('doc');
      final attempt = ruleRe('attemptId');
      const b = CityBoard('2971', 'seoul-kr', Difficulty.hard);
      expect(champ.hasMatch(b.champDoc), isTrue);
      expect(attempt.hasMatch(b.attemptId(0)), isTrue);
      expect(attempt.hasMatch(b.attemptId(999)), isTrue);
      for (final bad in [
        '2026-12_seoul-kr_g1',
        'Seoul_g1',
        'seoul-kr',
        'seoul-kr_g1/x',
      ]) {
        expect(champ.hasMatch(bad), isFalse, reason: bad);
      }
      expect(attempt.hasMatch('2971_${b.champDoc}_expert_0'), isFalse);
      expect(attempt.hasMatch('2971_${b.champDoc}_hard_1000'), isFalse);
      expect(attempt.hasMatch('2026-12_${b.champDoc}_hard_0'), isFalse);

      final world = WorldData.parse(
        File('assets/world/cities.json').readAsStringSync(),
        File('assets/world/map.bin').readAsBytesSync(),
      );
      for (final c in world.cities) {
        for (final d in cityDifficulties) {
          final cb = CityBoard('2971', c.id, d);
          expect(champ.hasMatch(cb.champDoc), isTrue, reason: cb.champDoc);
          expect(attempt.hasMatch(cb.attemptId(0)), isTrue, reason: c.id);
          expect(CityBoard.parse(cb.id), cb, reason: cb.id);
        }
      }
    });
  });
}
