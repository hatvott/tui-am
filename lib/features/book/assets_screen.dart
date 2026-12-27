import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/money.dart';
import '../../core/theme.dart';
import '../../core/wealth.dart';
import '../../data/database.dart';
import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import '../../ui/common.dart';
import '../../ui/forms.dart';

String unitLabel(AppL10n l, String unit) => switch (unit) {
      'chi' => l.unitChi,
      'luong' => l.unitLuong,
      'm2' => 'm²',
      _ => unit,
    };

/// Vàng, đất, tài sản khác: giá trị theo giá bạn nhập, lãi lỗ so với tiền mua.
class AssetsScreen extends ConsumerWidget {
  const AssetsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    final c = context.colors;
    final locale = Localizations.localeOf(context).languageCode;
    final items = ref.watch(assetsProvider).value ?? const <Asset>[];
    final total = items.fold<int>(0, (s, x) => s + assetValue(x.quantity, x.unitPrice));
    final hasGold = items.any((x) => x.type == assetGold);
    String money(int v, {bool sign = false}) => formatDong(v, locale: locale, sign: sign);

    return Scaffold(
      appBar: AppBar(title: Text(l.assetsTitle)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showAssetForm(context, ref),
        icon: const Icon(Icons.add),
        label: Text(l.addAsset),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(l.currentValue, style: TextStyle(color: c.mute)),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(money(total),
                        style: const TextStyle(fontSize: 38, fontWeight: FontWeight.w700, fontFeatures: tabular)),
                  ),
                  if (hasGold) ...[
                    const SizedBox(height: 8),
                    _GoldSummary(items: items),
                    OutlinedButton.icon(
                      onPressed: () => _updateGold(context, ref, items),
                      icon: const Icon(Icons.price_change_outlined),
                      label: Text(l.updateGoldPrice),
                    ),
                  ],
                ]),
              ),
            ),
            if (items.any((x) => x.type == assetLand))
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.open_in_new),
                title: Text(l.landCompare),
                subtitle: Text(l.landCompareSub),
                onTap: () => launchUrl(Uri.parse('https://batdongsan.com.vn/'), mode: LaunchMode.externalApplication),
              ),
            const SizedBox(height: 8),
            Text(l.priceDisclaimer, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 8),
            if (items.isEmpty) EmptyHint(icon: Icons.paid_outlined, text: l.assetsEmpty),
            for (final a in items)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => showAssetForm(context, ref, asset: a),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(children: [
                        CircleAvatar(
                          backgroundColor: c.track,
                          foregroundColor: Theme.of(context).colorScheme.onSurface,
                          child: Icon(switch (a.type) {
                            assetGold => Icons.paid_outlined,
                            assetLand => Icons.landscape_outlined,
                            _ => Icons.inventory_2_outlined,
                          }),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(a.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                            if (a.unit.isNotEmpty)
                              Text('${_qty(a.quantity)} ${unitLabel(l, a.unit)} × ${money(a.unitPrice)}',
                                  style: Theme.of(context).textTheme.bodySmall),
                            Text(l.priceAsOf(fmtDate(a.priceUpdatedAt)), style: Theme.of(context).textTheme.bodySmall),
                          ]),
                        ),
                        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                          Text(money(assetValue(a.quantity, a.unitPrice)),
                              style: const TextStyle(fontWeight: FontWeight.w700, fontFeatures: tabular)),
                          if (a.cost > 0)
                            Builder(builder: (_) {
                              final diff = assetValue(a.quantity, a.unitPrice) - a.cost;
                              final pct = gainPercent(assetValue(a.quantity, a.unitPrice), a.cost)!;
                              final p = '${pct >= 0 ? '+' : '-'}${_pct(pct.abs(), locale)}%';
                              return Text('${diff >= 0 ? l.profit(money(diff)) : l.loss(money(-diff))} ($p)',
                                  style: TextStyle(fontSize: 13, color: diff >= 0 ? c.thu : c.chi, fontWeight: FontWeight.w600));
                            }),
                        ]),
                      ]),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _updateGold(BuildContext context, WidgetRef ref, List<Asset> items) async {
    final l = AppL10n.of(context);
    final units = items.where((x) => x.type == assetGold).map((x) => x.unit).toSet();
    for (final u in units) {
      if (!context.mounted) return;
      final current = items.firstWhere((x) => x.type == assetGold && x.unit == u).unitPrice;
      final v = await askAmount(context, title: l.unitPricePer(unitLabel(l, u)), initial: current);
      if (v == null || v <= 0) return;
      await ref.read(databaseProvider).updateGoldPrice(u, v);
    }
  }
}

String _qty(double q) => q == q.roundToDouble() ? q.toInt().toString() : q.toString().replaceAll('.', ',');

Future<void> showAssetForm(BuildContext context, WidgetRef ref, {Asset? asset}) {
  final l = AppL10n.of(context);
  final db = ref.read(databaseProvider);
  var type = asset?.type ?? assetGold;
  var unit = asset?.unit ?? 'chi';
  final name = TextEditingController(text: asset?.name ?? '');
  final qty = TextEditingController(text: asset == null ? '' : _qty(asset.quantity));
  final price = TextEditingController(text: asset == null ? '' : '${asset.unitPrice}');
  final cost = TextEditingController(text: asset == null || asset.cost == 0 ? '' : '${asset.cost}');
  double? q() => type == assetGold ? double.tryParse(qty.text.replaceAll(',', '.')) : 1;
  return showFormSheet(
    context,
    title: asset == null ? l.addAsset : asset.name,
    canSave: () => name.text.trim().isNotEmpty && (q() ?? 0) > 0 && (parseAmount(price.text) ?? 0) > 0,
    onSave: () async {
      final p = parseAmount(price.text)!;
      final co = parseAmount(cost.text) ?? 0;
      if (asset == null) {
        await db.addAsset(
            type: type, name: name.text, quantity: q()!, unit: type == assetGold ? unit : '', unitPrice: p, cost: co);
      } else {
        await db.updateAsset(asset.id,
            name: name.text, quantity: q(), unitPrice: p == asset.unitPrice ? null : p, cost: co);
      }
    },
    extraAction: asset == null
        ? null
        : TextButton.icon(
            onPressed: () async {
              await db.removeAsset(asset.id);
              if (context.mounted) Navigator.pop(context);
            },
            icon: const Icon(Icons.delete_outline),
            label: Text(l.sold),
          ),
    fields: (ctx, setState) => [
      if (asset == null)
        SegmentedButton<String>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment(value: assetGold, label: Text(l.assetGoldType)),
            ButtonSegment(value: assetLand, label: Text(l.assetLandType)),
            ButtonSegment(value: assetOther, label: Text(l.assetOtherType)),
          ],
          selected: {type},
          onSelectionChanged: (s) => setState(() => type = s.first),
        ),
      TextField(
          controller: name,
          decoration: InputDecoration(labelText: l.assetName),
          onChanged: (_) => setState(() {})),
      if (type == assetGold)
        Row(children: [
          Expanded(
            child: TextField(
              controller: qty,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(labelText: l.quantity),
              onChanged: (_) => setState(() {}),
            ),
          ),
          const SizedBox(width: 12),
          SegmentedButton<String>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(value: 'chi', label: Text(l.unitChi)),
              ButtonSegment(value: 'luong', label: Text(l.unitLuong)),
            ],
            selected: {unit},
            onSelectionChanged: asset == null ? (s) => setState(() => unit = s.first) : null,
          ),
        ]),
      MoneyField(
        controller: price,
        label: type == assetGold ? l.unitPricePer(unitLabel(l, unit)) : l.currentValue,
        onChanged: () => setState(() {}),
      ),
      MoneyField(controller: cost, label: l.costLabel, onChanged: () => setState(() {})),
    ],
  );
}

String _pct(double v, String locale) => v.toStringAsFixed(1).replaceAll('.', locale == 'vi' ? ',' : '.');

/// Giá vàng nay, lãi/lỗ % tổng vàng đang giữ và đường giá theo ngày.
class _GoldSummary extends ConsumerWidget {
  const _GoldSummary({required this.items});
  final List<Asset> items;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    final c = context.colors;
    final locale = Localizations.localeOf(context).languageCode;
    final prices = ref.watch(goldPricesProvider).value ?? const <GoldPrice>[];
    final gold = items.where((x) => x.type == assetGold && x.cost > 0).toList();
    final value = gold.fold<int>(0, (s, x) => s + assetValue(x.quantity, x.unitPrice));
    final cost = gold.fold<int>(0, (s, x) => s + x.cost);
    final pct = gainPercent(value, cost);
    final last = prices.isEmpty ? null : prices.first;
    if (last == null && pct == null) return const SizedBox.shrink();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      if (pct != null)
        Text(
          l.goldGain('${value - cost >= 0 ? '+' : '-'}${_pct(pct.abs(), locale)}%'),
          style: TextStyle(fontWeight: FontWeight.w700, color: value - cost >= 0 ? c.thu : c.chi),
        ),
      if (last != null) ...[
        Text(l.goldNow(formatDong(last.buy, locale: locale)), style: Theme.of(context).textTheme.bodySmall),
        Text(l.goldAsOf(last.day.split('-').reversed.join('/'), last.source),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: c.mute)),
      ],
      if (prices.length >= 2)
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: SizedBox(
            height: 36,
            width: double.infinity,
            child: CustomPaint(painter: _LinePainter([for (final p in prices.reversed) p.buy.toDouble()], c.thu)),
          ),
        ),
    ]);
  }
}

class _LinePainter extends CustomPainter {
  _LinePainter(this.v, this.color);
  final List<double> v;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final lo = v.reduce((a, b) => a < b ? a : b), hi = v.reduce((a, b) => a > b ? a : b);
    final span = hi - lo == 0 ? 1 : hi - lo;
    final path = Path();
    for (var i = 0; i < v.length; i++) {
      final x = size.width * i / (v.length - 1);
      final y = size.height - (v[i] - lo) / span * size.height;
      i == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
    }
    canvas.drawPath(path, Paint()..color = color..style = PaintingStyle.stroke..strokeWidth = 2);
  }

  @override
  bool shouldRepaint(_LinePainter o) => o.v != v || o.color != color;
}
