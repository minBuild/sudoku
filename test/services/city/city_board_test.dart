import 'package:flutter_test/flutter_test.dart';
import 'package:sudoku/models/difficulty.dart';
import 'package:sudoku/services/city/city_board.dart';
import 'package:sudoku/services/sudoku_generator.dart';
import 'package:sudoku/services/weekly/iso_week.dart';

void main() {
  group('주 키 (UTC)', () {
    test('경계는 월요일 00:00 UTC = 한국 시간 월요일 09:00', () {
      expect(cityWeekKey(DateTime.utc(1970, 1, 4, 23, 59)), '0');
      expect(cityWeekKey(DateTime.utc(1970, 1, 5)), '1');
      expect(cityWeekKey(DateTime.utc(2026, 11, 29, 23, 59, 59)), '2969');
      expect(cityWeekKey(DateTime.utc(2026, 11, 30)), '2970');
      expect(cityWeekKey(DateTime.utc(2026, 12, 6, 23, 59, 59)), '2970');
      expect(cityWeekKey(DateTime.utc(2026, 12, 7)), '2971');
      // KST 12/7(월) 08:59 는 아직 지난주다.
      expect(cityWeekKey(DateTime.parse('2026-12-07T08:59:00+09:00')), '2970');
      expect(cityWeekKey(DateTime.parse('2026-12-07T09:00:00+09:00')), '2971');
    });

    test('주간 대결(ISO 주)과 같은 순간에 바뀐다', () {
      var t = DateTime.utc(2026, 12, 28, 12);
      for (var i = 0; i < 60; i++, t = t.add(const Duration(hours: 13))) {
        final a = t.subtract(const Duration(seconds: 1));
        expect(
          cityWeekKey(a) != cityWeekKey(t),
          isoWeekKey(a) != isoWeekKey(t),
          reason: '$t',
        );
      }
    });

    test('시작·끝 시각과 직전 주 (연도 넘김 포함)', () {
      expect(cityWeekStartUtc('2971'), DateTime.utc(2026, 12, 7));
      expect(cityWeekEndUtc('2971'), DateTime.utc(2026, 12, 14));
      expect(cityWeekEndUtc('2974'), nextWeekStartUtc(DateTime.utc(2027)));
      expect(previousCityWeekKey('2971'), '2970');
      expect(() => cityWeekEndUtc('2026-12'), throwsFormatException);
      expect(() => previousCityWeekKey('x'), throwsFormatException);
    });
  });

  group('보드', () {
    const b = CityBoard('2971', 'seoul-kr', Difficulty.hard);

    test('ID 형식과 parse 왕복', () {
      expect(b.id, '2971_seoul-kr_hard_g$kGeneratorVersion');
      expect(b.attemptId(3), '2971_seoul-kr_g${kGeneratorVersion}_hard_3');
      expect(CityBoard.parse(b.id), b);
    });

    test('1등 문서는 도시마다 1개라 주가 바뀌어도 같다', () {
      expect(b.champDoc, 'seoul-kr_g$kGeneratorVersion');
      expect(
        const CityBoard('2972', 'seoul-kr', Difficulty.easy).champDoc,
        b.champDoc,
      );
      expect(CityBoard.champDocOf('seoul-kr'), b.champDoc);
    });

    test('잘못된 ID 는 null (전문가·형식 오류·예전 달 키)', () {
      for (final s in [
        '2971_seoul-kr_expert_g1',
        '2026-12_seoul-kr_hard_g1',
        '2971_Seoul_hard_g1',
        '2971_seoul-kr_hard',
        '2971_seoul_kr_hard_g1',
        '297_seoul-kr_hard_g1',
      ]) {
        expect(CityBoard.parse(s), isNull, reason: s);
      }
    });

    test('시드는 주·도시·난이도마다 다르고 같은 입력이면 같다', () {
      final seeds = {
        for (final w in ['2971', '2972'])
          for (final c in ['seoul-kr', 'tokyo-jp'])
            for (final d in cityDifficulties) citySeed(w, c, d),
      };
      expect(seeds.length, 2 * 2 * cityDifficulties.length);
      expect(b.seed, citySeed('2971', 'seoul-kr', Difficulty.hard));
      expect(b.request.seed, b.seed);
      expect(b.request.weekKey, isNull, reason: '주간 캐시에 넣지 않는다');
    });

    test('도시 도전 난이도는 4개 (전문가 제외)', () {
      expect(cityDifficulties, [
        Difficulty.easy,
        Difficulty.normal,
        Difficulty.hard,
        Difficulty.hell,
      ]);
    });
  });

  group('CityPolicy', () {
    test('난이도별 하한과 24시간 상한', () {
      expect(CityPolicy.validMs(Difficulty.easy, 29999), isFalse);
      expect(CityPolicy.validMs(Difficulty.easy, 30000), isTrue);
      expect(CityPolicy.validMs(Difficulty.hell, 89999), isFalse);
      expect(CityPolicy.validMs(Difficulty.hell, CityPolicy.maxMs), isTrue);
      expect(
        CityPolicy.validMs(Difficulty.hard, CityPolicy.maxMs + 1),
        isFalse,
      );
      expect(CityPolicy.validMs(Difficulty.expert, 600000), isFalse);
    });

    test('매주 초기화: 지난 1등은 시간과 상관없이, 이번 주 1등은 더 빠를 때만 바꾼다', () {
      bool replaces(int? ms, String? wk, int mine) => CityPolicy.replaces(
        championMs: ms,
        championWeek: wk,
        week: '2971',
        ms: mine,
      );
      expect(replaces(null, null, 99999), isTrue);
      expect(replaces(100000, '2971', 100000), isFalse);
      expect(replaces(100000, '2971', 99999), isTrue);
      expect(replaces(60000, '2970', 300000), isTrue, reason: '지난주 1등');
      expect(replaces(60000, '', 300000), isTrue, reason: 'wk 없는 기록');
    });

    test('서버가 잰 시간과 30초 안', () {
      expect(CityPolicy.elapsedOk(serverElapsedMs: 130000, ms: 100000), isTrue);
      expect(
        CityPolicy.elapsedOk(serverElapsedMs: 130001, ms: 100000),
        isFalse,
      );
    });
  });
}
