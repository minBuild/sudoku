import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../firebase_options.dart';
import 'weekly/leaderboard_gateway.dart';

/// 주간 대결과 도시 도전이 같이 쓰는 Firebase 초기화·익명 로그인.
///
/// 처음 온라인 기능에 들어갈 때 lazy 초기화한다 (W5). 생성자에서 Firebase 를 만지지 않는다.
/// App Check(Play Integrity · DeviceCheck)를 켜서 진짜 앱이 보낸 요청에 토큰을 붙인다.
/// 콘솔에서 "적용(enforce)" 하기 전에는 토큰이 없어도 요청이 통과한다.
class FirebaseBootstrap {
  FirebaseBootstrap();

  static const timeout = LeaderboardGateway.timeout;

  Future<bool>? _init;

  Future<bool> ensureInit() {
    if (!firebaseConfigured) return Future.value(false);
    return _init ??= _initialize().then((ok) {
      if (!ok) _init = null; // 다음에 다시 시도한다.
      return ok;
    });
  }

  Future<bool> _initialize() async {
    try {
      try {
        await Firebase.initializeApp(
          options: currentFirebaseOptions,
        ).timeout(timeout);
      } on FirebaseException catch (e) {
        if (e.code != 'duplicate-app') rethrow;
      }
      await _activateAppCheck();
      // 미전송 기록은 앱의 대기열에만 둔다 (W8).
      FirebaseFirestore.instance.settings = const Settings(
        persistenceEnabled: false,
      );
      return true;
    } catch (e) {
      debugPrint('Firebase 초기화 실패: $e');
      return false;
    }
  }

  /// 실패해도 계속한다. 디버그 빌드는 디버그 공급자(로그의 토큰을 콘솔에 등록).
  Future<void> _activateAppCheck() async {
    try {
      await FirebaseAppCheck.instance
          .activate(
            providerAndroid: kDebugMode
                ? const AndroidDebugProvider()
                : const AndroidPlayIntegrityProvider(),
            providerApple: kDebugMode
                ? const AppleDebugProvider()
                : const AppleDeviceCheckProvider(),
          )
          .timeout(timeout);
    } catch (e) {
      debugPrint('App Check 활성화 실패: $e');
    }
  }

  /// 익명 uid. throw 하지 않는다.
  Future<LbResult<String>> ensureUser() async {
    try {
      if (!await ensureInit()) return const LbFail();
      final auth = FirebaseAuth.instance;
      // 콜드스타트 직후 currentUser 가 null 일 수 있어 복원을 먼저 기다린다 (W7).
      final restored = await auth.authStateChanges().first.timeout(timeout);
      final user =
          restored ?? (await auth.signInAnonymously().timeout(timeout)).user;
      if (user == null) throw StateError('익명 로그인 결과 없음');
      return LbOk(user.uid);
    } catch (e) {
      debugPrint('익명 로그인 실패: $e');
      return const LbFail();
    }
  }
}
