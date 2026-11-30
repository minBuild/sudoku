import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sudoku/services/purchase/entitlement_store.dart';
import 'package:sudoku/services/purchase/purchase_service.dart';
import 'package:sudoku/services/purchase/retry_ticket_store.dart';

ProductDetails _product(String id, String price) => ProductDetails(
  id: id,
  title: id,
  description: id,
  price: price,
  rawPrice: 1,
  currencyCode: 'USD',
);

PurchaseDetails _details(
  String id,
  PurchaseStatus status, {
  String? purchaseId,
  bool pending = true,
  String? error,
}) =>
    PurchaseDetails(
        purchaseID: purchaseId,
        productID: id,
        verificationData: PurchaseVerificationData(
          localVerificationData: '',
          serverVerificationData: '',
          source: 'test',
        ),
        transactionDate: null,
        status: status,
      )
      ..pendingCompletePurchase = pending
      ..error = error == null
          ? null
          : IAPError(source: 'test', code: 'x', message: error);

class _FakeIap implements InAppPurchase {
  final _purchases = StreamController<List<PurchaseDetails>>.broadcast();
  Set<String>? queried;
  int consumableBuys = 0;
  bool? lastAutoConsume;
  final completed = <PurchaseDetails>[];
  bool hasRetryProduct = true;

  void deliver(PurchaseDetails p) => _purchases.add([p]);

  @override
  Future<bool> isAvailable() async => true;

  @override
  Future<ProductDetailsResponse> queryProductDetails(
    Set<String> identifiers,
  ) async {
    queried = identifiers;
    return ProductDetailsResponse(
      productDetails: [
        _product(PurchaseService.productId, r'$0.49'),
        if (hasRetryProduct) _product(PurchaseService.retryProductId, r'$0.29'),
      ],
      notFoundIDs: const [],
    );
  }

  @override
  Future<bool> buyConsumable({
    required PurchaseParam purchaseParam,
    bool autoConsume = true,
  }) async {
    consumableBuys++;
    lastAutoConsume = autoConsume;
    return true;
  }

  @override
  Future<void> completePurchase(PurchaseDetails purchase) async =>
      completed.add(purchase);

  @override
  Future<void> restorePurchases({String? applicationUserName}) async {}

  @override
  Stream<List<PurchaseDetails>> get purchaseStream => _purchases.stream;

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError(invocation.memberName.toString());
}

void main() {
  late _FakeIap iap;
  late RetryTicketStore tickets;
  late PurchaseService service;
  late List<PurchaseDetails> consumed;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    iap = _FakeIap();
    tickets = RetryTicketStore(prefs);
    consumed = [];
    service = PurchaseService(
      EntitlementStore(prefs),
      iap: iap,
      tickets: tickets,
      androidConsume: (p) async => consumed.add(p),
    )..listen();
  });

  tearDown(() => debugDefaultTargetPlatformOverride = null);

  test('상품 조회에 재도전권을 넣고 스토어 가격으로 Ready', () async {
    await service.bootstrap();
    expect(iap.queried, {
      PurchaseService.productId,
      PurchaseService.retryProductId,
    });
    final s = service.retryState.value;
    expect(s, isA<PurchaseReady>());
    expect((s as PurchaseReady).price, r'$0.29');
  });

  test('재도전 상품이 스토어에 없으면 Unavailable, 광고 제거는 그대로', () async {
    iap.hasRetryProduct = false;
    await service.bootstrap();
    expect(service.retryState.value, isA<PurchaseUnavailable>());
    expect(service.state.value, isA<PurchaseReady>());
  });

  test('소모성으로 사고(자동 소비), 결제 중 중복 호출은 무시', () async {
    await service.bootstrap();
    await service.buyRetry();
    await service.buyRetry();
    expect(iap.consumableBuys, 1);
    expect(iap.lastAutoConsume, isTrue);
  });

  test('구매 완료 → 1장 지급·거래 종료, 같은 거래가 다시 와도 1장', () async {
    await service.bootstrap();
    await service.buyRetry();
    final p = _details(
      PurchaseService.retryProductId,
      PurchaseStatus.purchased,
      purchaseId: 'T1',
    );
    iap.deliver(p);
    await pumpEventQueue();
    iap.deliver(p);
    await pumpEventQueue();
    expect(tickets.tickets.value, 1);
    expect(iap.completed, hasLength(2));
    expect(service.retryState.value, isA<PurchaseReady>());
    await service.buyRetry();
    expect(iap.consumableBuys, 2, reason: '지급 뒤 다시 살 수 있다');
  });

  test('Android: 복원으로 온 미소비 구매는 지급하고 소비한다', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    await service.bootstrap();
    iap.deliver(
      _details(
        PurchaseService.retryProductId,
        PurchaseStatus.restored,
        purchaseId: 'GPA.1',
        pending: false,
      ),
    );
    await pumpEventQueue();
    expect(tickets.tickets.value, 1);
    expect(consumed, hasLength(1));
  });

  test('취소는 지급 없이 Ready, 오류는 스낵바용 오류를 보낸다', () async {
    await service.bootstrap();
    final errors = <PurchaseError>[];
    service.errors.listen(errors.add);
    await service.buyRetry();
    iap.deliver(
      _details(PurchaseService.retryProductId, PurchaseStatus.canceled),
    );
    await pumpEventQueue();
    expect(tickets.tickets.value, 0);
    expect(service.retryState.value, isA<PurchaseReady>());
    await service.buyRetry();
    iap.deliver(
      _details(
        PurchaseService.retryProductId,
        PurchaseStatus.error,
        error: 'declined',
      ),
    );
    await pumpEventQueue();
    expect(errors, [PurchaseError.purchaseFailed]);
    expect(tickets.tickets.value, 0);
  });

  test('대기(pending)면 처리 중 표시', () async {
    await service.bootstrap();
    iap.deliver(
      _details(PurchaseService.retryProductId, PurchaseStatus.pending),
    );
    await pumpEventQueue();
    expect(service.retryState.value, isA<PurchasePending>());
  });

  test('재도전권 저장소가 없으면 재도전 상품을 조회하지 않는다', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final plain = PurchaseService(EntitlementStore(prefs), iap: iap)..listen();
    await plain.bootstrap();
    expect(iap.queried, {PurchaseService.productId});
    expect(plain.retryState.value, isA<PurchaseUnavailable>());
  });
}
