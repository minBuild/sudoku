import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sudoku/services/purchase/retry_ticket_store.dart';

void main() {
  late SharedPreferences prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  test('지급·사용, 다시 읽어도 같다', () async {
    final s = RetryTicketStore(prefs);
    expect(s.tickets.value, 0);
    expect(await s.consume(), isFalse);
    expect(await s.grant('a'), isTrue);
    expect(await s.grant('b'), isTrue);
    expect(await s.consume(), isTrue);
    expect(RetryTicketStore(prefs).tickets.value, 1);
  });

  test('같은 거래가 다시 와도 한 번만 지급한다', () async {
    final s = RetryTicketStore(prefs);
    expect(await s.grant('tx'), isTrue);
    expect(await s.grant('tx'), isFalse);
    expect(await RetryTicketStore(prefs).grant('tx'), isFalse);
    expect(RetryTicketStore(prefs).tickets.value, 1);
  });

  test('거래 ID 가 없으면 매번 지급한다', () async {
    final s = RetryTicketStore(prefs);
    await s.grant(null);
    await s.grant('');
    expect(s.tickets.value, 2);
  });
}
