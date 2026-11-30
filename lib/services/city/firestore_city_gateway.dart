import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../../models/difficulty.dart';
import '../firebase_bootstrap.dart';
import '../weekly/leaderboard_gateway.dart';
import 'city_board.dart';
import 'city_gateway.dart';

/// Firestore 도시 도전.
///
/// - `cityChamps/{도시}_g{버전}`: 난이도 이름 필드마다 가장 최근 1등 `{ms, nick, uid, att, at, wk}`.
///   매주 초기화: `wk` 가 이번 주가 아니면 이번 주 첫 기록이 시간과 상관없이 1등이 된다.
/// - `cityStarts/{uid}/a/{주}_{champDoc}_{난이도}_{시도}`: 시작 시각 `{at, exp}` (만들기만 가능).
///
/// 규칙(`firebase/firestore.rules`)이 시작 기록부터 잰 서버 시간과 기록을 대조한다.
class FirestoreCityGateway implements CityGateway {
  FirestoreCityGateway(this._firebase);

  final FirebaseBootstrap _firebase;

  static const _t = CityGateway.timeout;

  DocumentReference<Map<String, dynamic>> _champ(String id) =>
      FirebaseFirestore.instance.collection('cityChamps').doc(id);

  DocumentReference<Map<String, dynamic>> _start(String uid, String attempt) =>
      FirebaseFirestore.instance
          .collection('cityStarts')
          .doc(uid)
          .collection('a')
          .doc(attempt);

  Future<LbResult<T>> _guard<T>(String what, Future<T> Function() body) async {
    try {
      if (!await _firebase.ensureInit()) return LbFail<T>();
      return LbOk<T>(await body().timeout(_t));
    } catch (e) {
      debugPrint('FirestoreCityGateway.$what 실패: $e');
      return LbFail<T>();
    }
  }

  @override
  Future<LbResult<String>> ensureUser() => _firebase.ensureUser();

  @override
  Future<LbResult<Champions>> champions(String champDoc) =>
      _guard('champions', () async {
        final d = await _champ(
          champDoc,
        ).get(const GetOptions(source: Source.server));
        return _parse(d.data());
      });

  @override
  Future<LbResult<void>> begin(
    String uid,
    String attemptId, {
    required DateTime expireAt,
  }) => _guard('begin', () async {
    await _start(uid, attemptId).set({
      'at': FieldValue.serverTimestamp(),
      'exp': Timestamp.fromDate(expireAt),
    });
  });

  @override
  Future<LbResult<ClaimResult>> claim(
    String champDoc,
    Difficulty d, {
    required String uid,
    required int ms,
    required String nick,
    required int attempt,
    required String week,
  }) async {
    try {
      if (!await _firebase.ensureInit()) return const LbFail();
      final ref = _champ(champDoc);
      final r = await FirebaseFirestore.instance
          .runTransaction<ClaimResult>((tx) async {
            final snap = await tx.get(ref);
            final cur = _entry(snap.data()?[d.name]);
            if (cur != null &&
                !CityPolicy.replaces(
                  championMs: cur.ms,
                  championWeek: cur.week,
                  week: week,
                  ms: ms,
                )) {
              return NotFaster(cur);
            }
            final entry = {
              'ms': ms,
              'nick': nick,
              'uid': uid,
              'att': attempt,
              'at': FieldValue.serverTimestamp(),
              'wk': week,
            };
            if (snap.exists) {
              tx.update(ref, {d.name: entry});
            } else {
              tx.set(ref, {d.name: entry});
            }
            return const Claimed();
          }, timeout: _t)
          .timeout(_t);
      return LbOk(r);
    } on FirebaseException catch (e) {
      debugPrint('FirestoreCityGateway.claim 실패: ${e.code} ${e.message}');
      // 규칙 거부는 다시 보내도 같다. 연결 문제와 구분한다.
      return e.code == 'permission-denied'
          ? const LbOk(ClaimRejected())
          : const LbFail();
    } catch (e) {
      debugPrint('FirestoreCityGateway.claim 실패: $e');
      return const LbFail();
    }
  }

  @override
  Future<LbResult<void>> updateNick(
    String champDoc,
    Difficulty d, {
    required String uid,
    required String nick,
  }) => _guard('updateNick', () async {
    await _champ(champDoc).update({
      '${d.name}.nick': nick,
      '${d.name}.at': FieldValue.serverTimestamp(),
    });
  });

  static Champions _parse(Map<String, dynamic>? m) => {
    for (final d in cityDifficulties)
      if (_entry(m?[d.name]) case final e?) d: e,
  };

  static ChampEntry? _entry(Object? v) {
    if (v is! Map) return null;
    final ms = v['ms'], uid = v['uid'], nick = v['nick'], wk = v['wk'];
    if (ms is! int || uid is! String) return null;
    return ChampEntry(
      uid: uid,
      ms: ms,
      nick: nick is String ? nick : '',
      week: wk is String ? wk : '',
    );
  }
}
