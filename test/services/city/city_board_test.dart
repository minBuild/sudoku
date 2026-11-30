import 'package:flutter_test/flutter_test.dart';
import 'package:sudoku/models/difficulty.dart';
import 'package:sudoku/services/city/city_board.dart';
import 'package:sudoku/services/sudoku_generator.dart';

void main() {
  group('달 키 (UTC)', () {
    test('경계는 1일 00:00 UTC = 한국 시간 09:00', () {
      expect(monthKey(DateTime.utc(2026, 11, 30, 23, 59)), '2026-11');
      expect(monthKey(DateTime.utc(2026, 12, 1)), '2026-12');
      // KST 12/1 08:59 는 아직 11월이다.
      expect(monthKey(DateTime.parse('2026-12-01T08:59:00+09:00')), '2026-11');
      expect(monthKey(DateTime.parse('2026-12-01T09:00:00+09:00')), '2026-12');
    });

    test('끝 시각과 직전 달 (연도 넘김 포함)', () {
      expect(monthEndUtc('2026-12'), DateTime.utc(2027, 1, 1));
      expect(monthEndUtc('2026-02'), DateTime.utc(2026, 3, 1));
      expect(previousMonthKey('2026-01'), '2025-12');
      expect(previousMonthKey('2026-12'), '2026-11');
      expect(() => monthEndUtc('2026-13'), throwsFormatException);
    });
  });

  group('보드', () {
    const b = CityBoard('2026-12', 'seoul-kr', Difficulty.hard);

    test('ID 형식과 parse 왕복', () {
      expect(b.id, '2026-12_seoul-kr_hard_g$kGeneratorVersion');
      expect(b.champDoc, '2026-12_seoul-kr_g$kGeneratorVersion');
      expect(b.attemptId(3), '2026-12_seoul-kr_g${kGeneratorVersion}_hard_3');
      expect(CityBoard.parse(b.id), b);
    });

    test('잘못된 ID 는 null (전문가·형식 오류)', () {
      for (final s in [
        '2026-12_seoul-kr_expert_g1',
        '2026-13_seoul-kr_hard_g1',
        '2026-12_Seoul_hard_g1',
        '2026-12_seoul-kr_hard',
        '2026-12_seoul_kr_hard_g1',
      ]) {
        expect(CityBoard.parse(s), isNull, reason: s);
      }
    });

    test('시드는 달·도시·난이도마다 다르고 같은 입력이면 같다', () {
      final seeds = {
        for (final m in ['2026-12', '2027-01'])
          for (final c in ['seoul-kr', 'tokyo-jp'])
            for (final d in cityDifficulties) citySeed(m, c, d),
      };
      expect(seeds.length, 2 * 2 * cityDifficulties.length);
      expect(b.seed, citySeed('2026-12', 'seoul-kr', Difficulty.hard));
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

    test('더 빠를 때만, 서버가 잰 시간과 30초 안', () {
      expect(CityPolicy.beats(championMs: null, ms: 99999), isTrue);
      expect(CityPolicy.beats(championMs: 100000, ms: 100000), isFalse);
      expect(CityPolicy.beats(championMs: 100000, ms: 99999), isTrue);
      expect(CityPolicy.elapsedOk(serverElapsedMs: 130000, ms: 100000), isTrue);
      expect(
        CityPolicy.elapsedOk(serverElapsedMs: 130001, ms: 100000),
        isFalse,
      );
    });
  });
}
