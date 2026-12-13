/// Mua trong ứng dụng: Premium mua một lần + ủng hộ (tiêu hao), qua App Store / Google Play.
/// Chỉ cửa hàng biết giao dịch; app chỉ lưu cờ "premium" trên máy.
library;

import 'dart:async';

import 'package:in_app_purchase/in_app_purchase.dart';

import '../data/database.dart';

/// Mã sản phẩm phải khớp cấu hình trên App Store Connect / Play Console (chưa tạo).
const premiumProductId = 'tuiam_premium';
const donateProductIds = ['tuiam_ungho_20k', 'tuiam_ungho_50k', 'tuiam_ungho_100k'];

/// Giá gợi ý hiển thị khi chưa lấy được giá từ cửa hàng (docs/01: 199.000đ; ủng hộ 20–100 nghìn).
const fallbackPrices = {
  premiumProductId: 199000,
  'tuiam_ungho_20k': 20000,
  'tuiam_ungho_50k': 50000,
  'tuiam_ungho_100k': 100000,
};

const premiumKey = 'premium';

enum StoreEvent { premiumUnlocked, thanks, pending, failed }

class StoreProduct {
  const StoreProduct(this.id, this.price);
  final String id;
  final String price; // đã định dạng theo cửa hàng
}

/// Cổng cửa hàng; bản mặc định (test, máy không có cửa hàng) luôn "không kết nối".
abstract class Store {
  Stream<StoreEvent> get events;
  Future<Map<String, StoreProduct>> products();
  Future<bool> buy(String id);
  Future<void> restore();
  void dispose();
}

class OfflineStore implements Store {
  const OfflineStore();
  @override
  Stream<StoreEvent> get events => const Stream.empty();
  @override
  Future<Map<String, StoreProduct>> products() async => const {};
  @override
  Future<bool> buy(String id) async => false;
  @override
  Future<void> restore() async {}
  @override
  void dispose() {}
}

class IapStore implements Store {
  IapStore(this._db) {
    _sub = _iap.purchaseStream.listen(_onPurchases, onError: (_) => _events.add(StoreEvent.failed));
  }

  final AppDatabase _db;
  final _iap = InAppPurchase.instance;
  final _events = StreamController<StoreEvent>.broadcast();
  final _details = <String, ProductDetails>{};
  StreamSubscription<List<PurchaseDetails>>? _sub;

  @override
  Stream<StoreEvent> get events => _events.stream;

  @override
  Future<Map<String, StoreProduct>> products() async {
    if (!await _iap.isAvailable()) return const {};
    final r = await _iap.queryProductDetails({premiumProductId, ...donateProductIds});
    for (final p in r.productDetails) {
      _details[p.id] = p;
    }
    return {for (final p in r.productDetails) p.id: StoreProduct(p.id, p.price)};
  }

  @override
  Future<bool> buy(String id) async {
    final p = _details[id];
    if (p == null) return false;
    final param = PurchaseParam(productDetails: p);
    return id == premiumProductId
        ? _iap.buyNonConsumable(purchaseParam: param)
        : _iap.buyConsumable(purchaseParam: param);
  }

  @override
  Future<void> restore() => _iap.restorePurchases();

  Future<void> _onPurchases(List<PurchaseDetails> list) async {
    for (final p in list) {
      switch (p.status) {
        case PurchaseStatus.purchased || PurchaseStatus.restored:
          if (p.productID == premiumProductId) {
            await _db.setSetting(premiumKey, '1');
            _events.add(StoreEvent.premiumUnlocked);
          } else if (p.status == PurchaseStatus.purchased) {
            _events.add(StoreEvent.thanks);
          }
        case PurchaseStatus.pending:
          _events.add(StoreEvent.pending);
        case PurchaseStatus.error:
          _events.add(StoreEvent.failed);
        case PurchaseStatus.canceled:
          break;
      }
      if (p.pendingCompletePurchase) await _iap.completePurchase(p);
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    _events.close();
  }
}
