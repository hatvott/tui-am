import 'package:flutter/foundation.dart' show LicenseRegistry, LicenseEntryWithLineBreaks;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import '../backup/backup_screen.dart';

/// "Dữ liệu của bạn" + giới thiệu: chứng minh app chỉ chạy trên máy, người dùng tự kiểm được.
class DataScreen extends ConsumerWidget {
  const DataScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    final c = context.colors;
    final txCount = ref.watch(allTransactionsProvider).value?.length ?? 0;
    final catCount = ref.watch(categoriesProvider).value?.where((x) => !x.hidden).length ?? 0;
    return Scaffold(
      appBar: AppBar(title: Text(l.dataTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Chip(
                avatar: Icon(Icons.phone_android, size: 18, color: c.thu),
                label: Text(l.dataOnDevice),
                backgroundColor: c.ok,
                side: BorderSide.none,
              ),
            ),
            const SizedBox(height: 8),
            Text(l.dataPoints, style: const TextStyle(height: 1.5)),
            const SizedBox(height: 12),
            Text(l.dataCounts(txCount, catCount), style: TextStyle(color: c.mute)),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () =>
                  Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const BackupScreen())),
              icon: const Icon(Icons.backup_outlined),
              label: Text(l.backupTitle),
            ),
            const Divider(height: 40),
            Text(l.aboutTitle, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(l.aboutBody),
            const SizedBox(height: 8),
            FutureBuilder<PackageInfo>(
              future: PackageInfo.fromPlatform(),
              builder: (context, snap) => Text(
                snap.hasData ? l.version('${snap.data!.version} (${snap.data!.buildNumber})') : ' ',
                style: TextStyle(color: c.mute),
              ),
            ),
            TextButton(
              onPressed: () => showLicensePage(context: context, applicationName: 'Túi Ấm'),
              child: Text(l.licenses),
            ),
          ],
        ),
      ),
    );
  }
}

/// Đăng ký giấy phép SIL OFL 1.1 của font Noto Sans để hiện trong trang giấy phép.
void registerFontLicense() {
  LicenseRegistry.addLicense(() async* {
    final text = await rootBundle.loadString('assets/fonts/OFL.txt');
    yield LicenseEntryWithLineBreaks(['Noto Sans'], text);
  });
}
