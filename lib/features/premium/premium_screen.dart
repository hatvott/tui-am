import 'dart:async';

import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/money.dart';
import '../../core/store.dart';
import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../../providers.dart';

/// Premium mua một lần + ủng hộ. Giá lấy từ cửa hàng; chưa kết nối thì hiện giá gợi ý và báo rõ.
class PremiumScreen extends ConsumerStatefulWidget {
  const PremiumScreen({super.key});

  @override
  ConsumerState<PremiumScreen> createState() => _PremiumScreenState();
}

class _PremiumScreenState extends ConsumerState<PremiumScreen> {
  Map<String, StoreProduct>? _products;
  StreamSubscription<StoreEvent>? _sub;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final store = ref.read(storeProvider);
    _sub = store.events.listen(_onEvent);
    store.products().then((p) {
      if (mounted) setState(() => _products = p);
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  void _snack(String s) => ScaffoldMessenger.of(context)
    ..clearSnackBars()
    ..showSnackBar(SnackBar(content: Text(s)));

  void _onEvent(StoreEvent e) {
    if (!mounted) return;
    final l = AppL10n.of(context);
    setState(() => _busy = false);
    _snack(switch (e) {
      StoreEvent.premiumUnlocked => l.premiumUnlocked,
      StoreEvent.thanks => l.thanksDonate,
      StoreEvent.pending => l.purchasePending,
      StoreEvent.failed => l.purchaseFailed,
    });
  }

  String _price(String id, String locale) =>
      _products?[id]?.price ?? formatDong(fallbackPrices[id] ?? 0, locale: locale);

  Future<void> _buy(String id) async {
    final l = AppL10n.of(context);
    if (_products?[id] == null) return _snack(l.storeUnavailable);
    setState(() => _busy = true);
    final ok = await ref.read(storeProvider).buy(id);
    if (!ok && mounted) {
      setState(() => _busy = false);
      _snack(l.purchaseFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.colors;
    final locale = Localizations.localeOf(context).languageCode;
    final owned = ref.watch(premiumProvider).value ?? false;
    final connected = _products != null && _products!.isNotEmpty;
    return Scaffold(
      appBar: AppBar(title: Text(l.premiumTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Icon(Icons.workspace_premium_outlined, color: c.thu),
                      const SizedBox(width: 8),
                      Text(l.premiumName, style: Theme.of(context).textTheme.titleLarge),
                    ]),
                    const SizedBox(height: 12),
                    Text(l.premiumPoints, style: const TextStyle(height: 1.5)),
                    const SizedBox(height: 16),
                    if (owned)
                      Text(l.premiumOwned, style: TextStyle(color: c.thu, fontWeight: FontWeight.w600))
                    else ...[
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: _busy || _products == null ? null : () => _buy(premiumProductId),
                          child: Text(l.premiumBuy(_price(premiumProductId, locale))),
                        ),
                      ),
                      TextButton(
                        onPressed: _busy ? null : () => ref.read(storeProvider).restore(),
                        child: Text(l.restorePurchases),
                      ),
                      if (kDebugMode)
                        TextButton(
                          onPressed: () => ref.read(databaseProvider).setSetting(premiumKey, '1'),
                          child: Text(l.devUnlock),
                        ),
                    ],
                  ],
                ),
              ),
            ),
            if (_products != null && !connected)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(l.storeUnavailable, style: TextStyle(color: c.mute)),
              ),
            const SizedBox(height: 16),
            Text(l.donateTitle, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(l.donateBody, style: TextStyle(color: c.mute, height: 1.4)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final id in donateProductIds)
                  OutlinedButton.icon(
                    onPressed: _busy || _products == null ? null : () => _buy(id),
                    icon: const Icon(Icons.local_cafe_outlined),
                    label: Text(_price(id, locale)),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
