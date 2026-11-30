import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 도시 도전 재도전권 (소모성 상품 `city_retry` 1개 = 1장). 기기에만 저장한다.
///
/// 같은 거래가 다시 전달돼도(iOS 미완료 거래 재전송, Android 미소비 구매 복원)
/// 한 번만 지급하도록 처리한 거래 ID 를 기억한다.
class RetryTicketStore {
  RetryTicketStore(this._prefs)
    : tickets = ValueNotifier(_prefs.getInt(_countKey) ?? 0);

  static const _countKey = 'city_retry_tickets_v1';
  static const _seenKey = 'city_retry_seen_v1';
  static const _maxSeen = 50;

  final SharedPreferences _prefs;

  /// 남은 재도전권.
  final ValueNotifier<int> tickets;

  List<String> get _seen {
    try {
      final raw = _prefs.getString(_seenKey);
      if (raw == null) return [];
      return (jsonDecode(raw) as List).whereType<String>().toList();
    } catch (_) {
      return [];
    }
  }

  /// 거래 1건을 지급한다. 이미 지급한 거래면 false.
  Future<bool> grant(String? transactionId) async {
    final seen = _seen;
    if (transactionId != null && transactionId.isNotEmpty) {
      if (seen.contains(transactionId)) return false;
      seen.add(transactionId);
      while (seen.length > _maxSeen) {
        seen.removeAt(0);
      }
    }
    tickets.value++;
    await _save(seen);
    return true;
  }

  /// 1장 쓴다. 없으면 false.
  Future<bool> consume() async {
    if (tickets.value <= 0) return false;
    tickets.value--;
    await _save(null);
    return true;
  }

  Future<void> _save(List<String>? seen) async {
    try {
      await _prefs.setInt(_countKey, tickets.value);
      if (seen != null) await _prefs.setString(_seenKey, jsonEncode(seen));
    } catch (e) {
      debugPrint('RetryTicketStore: 저장 실패 ($e)');
    }
  }
}
