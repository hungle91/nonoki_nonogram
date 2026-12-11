import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'analytics.dart';

/// The one non-consumable product and the local `unlocked` flag
/// (system-design.md section 8.3, D11).
class PurchaseStore extends ChangeNotifier {
  PurchaseStore(this._prefs, this._analytics);

  static const productId = 'nonogram_full_unlock';

  final SharedPreferences _prefs;
  final Analytics _analytics;
  InAppPurchase? _iap;
  StreamSubscription<List<PurchaseDetails>>? _sub;

  /// Only ever goes from false to true. Never revoked (D11).
  bool get unlocked => _prefs.getBool('unlocked') ?? false;

  /// Null until the store answers; the paywall shows its localized price.
  ProductDetails? product;
  bool storeAvailable = false;
  bool busy = false;

  /// Starts listening for the whole app life. Not awaited at launch.
  Future<void> init() async {
    final iap = _iap = InAppPurchase.instance;
    _sub = iap.purchaseStream.listen(_onPurchases, onError: (Object e) {
      busy = false;
      notifyListeners();
    });
    storeAvailable = await iap.isAvailable();
    if (storeAvailable) {
      final res = await iap.queryProductDetails({productId});
      product = res.productDetails.firstOrNull;
      // iOS restores only from the Restore button: it can raise an Apple ID prompt.
      if (Platform.isAndroid && !unlocked) await iap.restorePurchases();
    }
    notifyListeners();
  }

  Future<void> buy() async {
    final iap = _iap, p = product;
    if (iap == null || p == null) return;
    busy = true;
    notifyListeners();
    await iap.buyNonConsumable(purchaseParam: PurchaseParam(productDetails: p));
  }

  Future<void> restore() async {
    await _iap?.restorePurchases();
  }

  Future<void> _onPurchases(List<PurchaseDetails> list) async {
    for (final p in list) {
      if (p.productID != productId) continue;
      final ok = p.status == PurchaseStatus.purchased ||
          p.status == PurchaseStatus.restored;
      if (ok && !unlocked) {
        await _prefs.setBool('unlocked', true);
        if (p.status == PurchaseStatus.purchased) {
          final d = product;
          _analytics.purchase(productId, d?.rawPrice ?? 0, d?.currencyCode ?? '');
        } else {
          _analytics.purchaseRestore();
        }
      }
      if (p.pendingCompletePurchase) await _iap?.completePurchase(p);
      if (p.status != PurchaseStatus.pending) busy = false;
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
