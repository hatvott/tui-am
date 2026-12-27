import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/gold_feed.dart';
import '../../core/prefs.dart';
import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import '../about/data_screen.dart';
import '../export/export_screen.dart';
import '../premium/premium_screen.dart';
import '../backup/backup_screen.dart';
import '../budget/budget_screen.dart';
import '../categories/categories_screen.dart';
import 'notif_setup_screen.dart';
import 'recurring_screen.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    final prefs = ref.watch(prefsProvider);
    final n = ref.read(prefsProvider.notifier);
    final c = context.colors;

    Widget section(String title, Widget child) => Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );

    Widget choices<T>(List<(T, String)> items, T current, void Function(T) onPick) => Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final it in items)
          ChoiceChip(
            selected: it.$1 == current,
            showCheckmark: false,
            label: Text(it.$2),
            onSelected: (_) => onPick(it.$1),
          ),
      ],
    );

    return Scaffold(
      appBar: AppBar(title: Text(l.settings)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            section(
              l.language,
              choices<String?>(
                [(null, l.languageSystem), ('vi', l.languageVi), ('en', l.languageEn)],
                prefs.languageCode,
                n.setLanguage,
              ),
            ),
            section(
              l.theme,
              choices<ThemeMode>(
                [
                  (ThemeMode.system, l.themeSystem),
                  (ThemeMode.light, l.themeLight),
                  (ThemeMode.dark, l.themeDark),
                ],
                prefs.themeMode,
                n.setTheme,
              ),
            ),
            section(
              l.textSize,
              choices<double>(
                [
                  (kTextScales[0], l.textNormal),
                  (kTextScales[1], l.textLarge),
                  (kTextScales[2], l.textXLarge),
                ],
                prefs.textScale,
                n.setTextScale,
              ),
            ),
            // Bản `full` (--dart-define=NOTIF_LISTENER=true), chỉ Android.
            if (const bool.fromEnvironment('NOTIF_LISTENER') && !kIsWeb && Platform.isAndroid)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.notifications_active_outlined),
                title: Text(l.notifTitle),
                trailing: const Icon(Icons.chevron_right),
                onTap: () =>
                    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const NotifSetupScreen())),
              ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.flag_outlined),
              title: Text(l.budgets),
              trailing: const Icon(Icons.chevron_right),
              onTap: () =>
                  Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const BudgetScreen())),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.category_outlined),
              title: Text(l.categories),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(
                context,
              ).push(MaterialPageRoute<void>(builder: (_) => const CategoriesScreen())),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.event_repeat_outlined),
              title: Text(l.recurring),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(
                context,
              ).push(MaterialPageRoute<void>(builder: (_) => const RecurringScreen())),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.download_outlined),
              title: Text(l.bookExport),
              subtitle: Text(l.exportSub),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context)
                  .push(MaterialPageRoute<void>(builder: (_) => const ExportScreen())),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.workspace_premium_outlined),
              title: Text(l.premiumTitle),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context)
                  .push(MaterialPageRoute<void>(builder: (_) => const PremiumScreen())),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.backup_outlined),
              title: Text(l.backupTitle),
              trailing: const Icon(Icons.chevron_right),
              onTap: () =>
                  Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const BackupScreen())),
            ),
            const _GoldAutoTile(),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.verified_user_outlined),
              title: Text('${l.dataTitle} · ${l.aboutTitle}'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () =>
                  Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const DataScreen())),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.lock_outline, size: 18, color: c.mute),
                const SizedBox(width: 8),
                Expanded(child: Text(l.privacyNote, style: Theme.of(context).textTheme.bodySmall)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}


/// Công tắc tự cập nhật giá vàng (mặc định tắt). Bật thì tải ngay một lần.
class _GoldAutoTile extends ConsumerWidget {
  const _GoldAutoTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    final db = ref.watch(databaseProvider);
    return StreamBuilder<String?>(
      stream: db.watchSetting(goldAutoKey),
      builder: (context, snap) => SwitchListTile(
        contentPadding: EdgeInsets.zero,
        secondary: const Icon(Icons.trending_up),
        title: Text(l.goldAuto),
        subtitle: Text(l.goldAutoSub),
        value: snap.data == '1',
        onChanged: (v) async {
          await db.setSetting(goldAutoKey, v ? '1' : '0');
          if (v) await autoUpdateGold(db, force: true);
        },
      ),
    );
  }
}
