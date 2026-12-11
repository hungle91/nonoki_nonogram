import 'package:material_ui/material_ui.dart';

import '../../app.dart';
import '../../data/purchase_store.dart';

/// S5. Pops with true once the purchase unlocks everything.
/// No countdowns, crossed-out prices or "best value" tags.
class PaywallScreen extends StatefulWidget {
  const PaywallScreen({super.key, required this.source});

  /// `locked_puzzle` or `settings`.
  final String source;

  @override
  State<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends State<PaywallScreen> {
  PurchaseStore? _purchase;
  late final bool _wasUnlocked;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_purchase != null) return;
    final scope = AppScope.of(context);
    _purchase = scope.purchase..addListener(_onPurchase);
    _wasUnlocked = scope.purchase.unlocked;
    scope.analytics.paywallView(widget.source);
  }

  void _onPurchase() {
    if (!_wasUnlocked && _purchase!.unlocked && mounted) Navigator.pop(context, true);
  }

  @override
  void dispose() {
    _purchase?.removeListener(_onPurchase);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final purchase = AppScope.of(context).purchase;
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: purchase,
          builder: (context, _) => ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Text(l10n.paywallTitle, style: text.titleLarge),
                    const SizedBox(height: 16),
                    for (final line in [l10n.paywallLine1, l10n.paywallLine2, l10n.paywallLine3, l10n.paywallLine4])
                      Padding(padding: const EdgeInsets.only(bottom: 4), child: Text(line, style: text.bodyLarge)),
                    const SizedBox(height: 16),
                    if (purchase.unlocked)
                      Text(l10n.alreadyUnlocked, style: text.bodyLarge)
                    else if (purchase.product == null)
                      Text(l10n.storeUnavailable, style: text.bodyLarge)
                    else ...[
                      // The store's localized price string, never a hard-coded price.
                      Text(purchase.product!.price, style: text.titleMedium),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: purchase.busy ? null : purchase.buy,
                        child: Text(l10n.unlockEverything),
                      ),
                    ],
                    const SizedBox(height: 8),
                    TextButton(onPressed: purchase.restore, child: Text(l10n.restorePurchases)),
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
