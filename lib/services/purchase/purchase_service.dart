import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';
import 'package:in_app_purchase_storekit/in_app_purchase_storekit.dart';

import 'entitlement_store.dart';
import 'retry_ticket_store.dart';

/// 스낵바로 알릴 구매 오류. 문구는 UI 에서 번역한다.
enum PurchaseError { purchaseFailed, restoreFailed, restoreNone }

sealed class PurchaseUiState {
  const PurchaseUiState();
}

final class PurchaseLoading extends PurchaseUiState {
  const PurchaseLoading();
}

final class PurchaseUnavailable extends PurchaseUiState {
  const PurchaseUnavailable(this.reason);
  final String reason;
}

final class PurchaseReady extends PurchaseUiState {
  const PurchaseReady(this.price, this.currencyCode);

  /// 스토어가 돌려준 표시 가격 (`ProductDetails.price`).
  final String price;
  final String currencyCode;
}

final class PurchasePending extends PurchaseUiState {
  const PurchasePending();
}

final class PurchaseOwned extends PurchaseUiState {
  const PurchaseOwned();
}

abstract interface class PurchaseGateway {
  ValueListenable<PurchaseUiState> get state;

  /// 스낵바용 오류.
  Stream<PurchaseError> get errors;

  /// Ready 에서만 동작한다. 중복 호출은 무시.
  Future<void> buy();

  /// 도시 도전 재도전권(소모성) 상품 상태. [PurchaseOwned] 는 쓰지 않는다.
  ValueListenable<PurchaseUiState> get retryState;

  /// 재도전권 1장 구매. 지급되면 [RetryTicketStore.tickets] 가 늘어난다.
  /// Ready 에서만 동작하고 중복 호출은 무시한다.
  Future<void> buyRetry();

  Future<void> restore();

  /// 스토어 연결과 상품 조회. throw 하지 않는다.
  Future<void> bootstrap();
}

class PurchaseService implements PurchaseGateway {
  static const productId = 'remove_ads';

  /// 도시 도전 재도전 1회 (소모성).
  static const retryProductId = 'city_retry';
  static const _stepTimeout = Duration(seconds: 10);

  PurchaseService(
    this._entitlement, {
    InAppPurchase? iap,
    Future<void> Function()? iosSync,
    RetryTicketStore? tickets,
    Future<void> Function(PurchaseDetails)? androidConsume,
  }) : _iapOverride = iap,
       _iosSyncOverride = iosSync,
       _tickets = tickets,
       _androidConsumeOverride = androidConsume,
       _state = ValueNotifier(
         _entitlement.adsRemoved.value
             ? const PurchaseOwned()
             : const PurchaseLoading(),
       ),
       _retryState = ValueNotifier(
         tickets == null
             ? const PurchaseUnavailable('no ticket store')
             : const PurchaseLoading(),
       );

  final EntitlementStore _entitlement;
  final InAppPurchase? _iapOverride;
  final Future<void> Function()? _iosSyncOverride;
  final RetryTicketStore? _tickets;
  final Future<void> Function(PurchaseDetails)? _androidConsumeOverride;
  final ValueNotifier<PurchaseUiState> _state;
  final ValueNotifier<PurchaseUiState> _retryState;
  final _errors = StreamController<PurchaseError>.broadcast();
  StreamSubscription<List<PurchaseDetails>>? _sub;
  ProductDetails? _product;
  ProductDetails? _retryProduct;
  bool _busy = false;
  bool _retryBusy = false;
  bool _restoring = false;

  InAppPurchase get _iap => _iapOverride ?? InAppPurchase.instance;

  Future<void> _iosSync() =>
      _iosSyncOverride?.call() ??
      _iap.getPlatformAddition<InAppPurchaseStoreKitPlatformAddition>().sync();

  bool get _isAndroid => defaultTargetPlatform == TargetPlatform.android;

  bool get _isIos => defaultTargetPlatform == TargetPlatform.iOS;

  @override
  ValueListenable<PurchaseUiState> get state => _state;

  @override
  ValueListenable<PurchaseUiState> get retryState => _retryState;

  /// 복원된(소비되지 않은) Android 소모성 구매를 소비한다. 그래야 다시 살 수 있다.
  Future<void> _androidConsume(PurchaseDetails p) async {
    final f = _androidConsumeOverride;
    if (f != null) return f(p);
    await _iap
        .getPlatformAddition<InAppPurchaseAndroidPlatformAddition>()
        .consumePurchase(p);
  }

  @override
  Stream<PurchaseError> get errors => _errors.stream;

  /// runApp 전에 동기로 구독한다 (D13).
  void listen() {
    if (_sub != null) return;
    try {
      _sub = _iap.purchaseStream.listen(
        _onPurchases,
        onError: (Object e) => debugPrint('IAP stream 오류: $e'),
      );
    } catch (e) {
      debugPrint('IAP listen 오류: $e');
    }
  }

  /// isAvailable → queryProductDetails, 그다음 restorePurchases.
  @override
  Future<void> bootstrap() async {
    await _queryProduct();
    // iOS 도 자동 복원. SK2 restorePurchases 는 currentEntitlements 만 확인해
    // 로그인 창을 띄우지 않는다. sync 는 사용자가 누른 복원에서만 부른다.
    if (!_entitlement.adsRemoved.value) {
      try {
        await _iap.restorePurchases().timeout(_stepTimeout);
      } catch (e) {
        debugPrint('IAP restore 오류: $e'); // 사용자 동작이 아니므로 스낵바 없음
      }
    }
  }

  /// 스토어 연결과 상품 조회. throw 하지 않는다.
  Future<void> _queryProduct() async {
    try {
      final available = await _iap.isAvailable().timeout(_stepTimeout);
      if (!available) {
        _setIfNotOwned(const PurchaseUnavailable('store unavailable'));
        _setRetry(const PurchaseUnavailable('store unavailable'));
        return;
      }

      final resp = await _iap
          .queryProductDetails({
            productId,
            if (_tickets != null) retryProductId,
          })
          .timeout(_stepTimeout);
      if (_tickets != null) {
        final rp = resp.productDetails
            .where((e) => e.id == retryProductId)
            .firstOrNull;
        if (rp == null) {
          _setRetry(const PurchaseUnavailable('product not found'));
        } else {
          debugPrint(
            'IAP retry price=${rp.price} raw=${rp.rawPrice} cur=${rp.currencyCode}',
          );
          _retryProduct = rp;
          _setRetry(_retryReady());
        }
      }
      final p = resp.productDetails.where((e) => e.id == productId).firstOrNull;
      if (resp.notFoundIDs.contains(productId) || p == null) {
        _setIfNotOwned(const PurchaseUnavailable('product not found'));
        return;
      }
      debugPrint(
        'IAP price=${p.price} raw=${p.rawPrice} cur=${p.currencyCode}',
      );
      _product = p;
      _setIfNotOwned(_ready());
    } catch (e) {
      debugPrint('IAP bootstrap 오류: $e');
      if (_product == null) {
        _setIfNotOwned(const PurchaseUnavailable('bootstrap failed'));
      }
      if (_retryProduct == null) {
        _setRetry(const PurchaseUnavailable('bootstrap failed'));
      }
    }
  }

  @override
  Future<void> buy() async {
    final p = _product;
    if (_busy || p == null || _state.value is! PurchaseReady) return;
    _busy = true;
    try {
      final started = await _iap.buyNonConsumable(
        purchaseParam: PurchaseParam(productDetails: p),
      );
      if (!started) _busy = false;
    } catch (e) {
      debugPrint('IAP buy 오류: $e');
      _busy = false;
      _errors.add(PurchaseError.purchaseFailed);
    }
  }

  @override
  Future<void> buyRetry() async {
    final p = _retryProduct;
    if (_retryBusy || p == null || _retryState.value is! PurchaseReady) return;
    _retryBusy = true;
    try {
      // Android 는 플러그인이 지급 전에 소비한다(autoConsume). iOS 는 completePurchase 로 끝낸다.
      final started = await _iap.buyConsumable(
        purchaseParam: PurchaseParam(productDetails: p),
      );
      if (!started) _retryBusy = false;
    } catch (e) {
      debugPrint('IAP buyRetry 오류: $e');
      _retryBusy = false;
      _errors.add(PurchaseError.purchaseFailed);
    }
  }

  @override
  Future<void> restore() => _restore(userInitiated: true);

  Future<void> _restore({required bool userInitiated}) async {
    if (_restoring) return;
    _restoring = true;
    try {
      if (_isIos && userInitiated) {
        await _iosSync(); // Apple 인증 창 → 타임아웃 없음
        await _iap.restorePurchases();
      } else {
        await _iap.restorePurchases().timeout(_stepTimeout);
      }
      if (userInitiated) {
        await Future<void>.delayed(const Duration(milliseconds: 300));
        if (!_entitlement.adsRemoved.value) {
          _errors.add(PurchaseError.restoreNone);
        }
      }
    } catch (e) {
      debugPrint('IAP restore 오류: $e');
      if (userInitiated) _errors.add(PurchaseError.restoreFailed);
    } finally {
      _restoring = false;
    }
  }

  Future<void> _onPurchases(List<PurchaseDetails> list) async {
    for (final p in list) {
      try {
        if (p.productID == retryProductId) {
          await _onRetryPurchase(p);
        } else if (p.productID == productId) {
          switch (p.status) {
            case PurchaseStatus.purchased:
            case PurchaseStatus.restored:
              await _entitlement.grant();
              _state.value = const PurchaseOwned();
              _busy = false;
            case PurchaseStatus.pending:
              _setIfNotOwned(const PurchasePending());
            case PurchaseStatus.error:
              _busy = false;
              _revert();
              final msg = p.error?.message ?? '';
              if (_isAndroid && msg.contains('itemAlreadyOwned')) {
                unawaited(_restore(userInitiated: false));
              } else {
                _errors.add(PurchaseError.purchaseFailed);
              }
            case PurchaseStatus.canceled:
              _busy = false;
              _revert();
          }
        }
        // 상태와 관계없이 complete 해야 환불·재시도 루프가 생기지 않는다.
        if (p.pendingCompletePurchase) {
          await _iap.completePurchase(p);
        }
      } catch (e) {
        debugPrint('IAP 처리 오류: $e');
      }
    }
  }

  Future<void> _onRetryPurchase(PurchaseDetails p) async {
    switch (p.status) {
      case PurchaseStatus.purchased:
      case PurchaseStatus.restored:
        final tickets = _tickets;
        if (tickets != null) {
          await tickets.grant(p.purchaseID);
          // 복원으로 온 구매는 아직 소비되지 않았다. 소비해야 다시 살 수 있다.
          if (_isAndroid && p.status == PurchaseStatus.restored) {
            await _androidConsume(p);
          }
        }
        _retryBusy = false;
        _setRetry(_retryReady());
      case PurchaseStatus.pending:
        _setRetry(const PurchasePending());
      case PurchaseStatus.error:
        _retryBusy = false;
        _setRetry(_retryReady());
        final msg = p.error?.message ?? '';
        if (_isAndroid && msg.contains('itemAlreadyOwned')) {
          // 소비되지 않은 지난 구매가 있다. 복원으로 받아 지급·소비한다.
          unawaited(_restore(userInitiated: false));
        } else {
          _errors.add(PurchaseError.purchaseFailed);
        }
      case PurchaseStatus.canceled:
        _retryBusy = false;
        _setRetry(_retryReady());
    }
  }

  PurchaseUiState _retryReady() {
    final p = _retryProduct;
    if (p == null) return const PurchaseUnavailable('no product');
    return PurchaseReady(p.price, p.currencyCode);
  }

  void _setRetry(PurchaseUiState s) {
    if (_tickets == null) return;
    _retryState.value = s;
  }

  PurchaseUiState _ready() {
    final p = _product;
    if (p == null) return const PurchaseUnavailable('no product');
    return PurchaseReady(p.price, p.currencyCode);
  }

  void _revert() => _setIfNotOwned(_ready());

  void _setIfNotOwned(PurchaseUiState s) {
    if (_state.value is PurchaseOwned) return;
    _state.value = s;
  }

  void dispose() {
    _sub?.cancel();
    _errors.close();
  }
}
