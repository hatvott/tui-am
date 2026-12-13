import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/theme.dart';
import '../../data/backup.dart';
import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import '../../ui/forms.dart';

const lastBackupKey = 'lastBackupAt';

/// Sao lưu tệp mã hoá bằng mật khẩu, chia sẻ qua hộp chia sẻ của máy; khôi phục từ tệp.
class BackupScreen extends ConsumerStatefulWidget {
  const BackupScreen({super.key});

  @override
  ConsumerState<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends ConsumerState<BackupScreen> {
  final _pw = TextEditingController();
  final _pw2 = TextEditingController();
  bool _busy = false;
  DateTime? _last;

  @override
  void initState() {
    super.initState();
    ref.read(databaseProvider).getSetting(lastBackupKey).then((v) {
      if (mounted && v != null) setState(() => _last = DateTime.tryParse(v));
    });
  }

  @override
  void dispose() {
    _pw.dispose();
    _pw2.dispose();
    super.dispose();
  }

  void _snack(String s) => ScaffoldMessenger.of(context)
    ..clearSnackBars()
    ..showSnackBar(SnackBar(content: Text(s)));

  String _err(AppL10n l, Object e) => switch (e) {
    BackupException(reason: 'notBackup') => l.errNotBackup,
    BackupException(reason: 'newerVersion') => l.errNewer,
    _ => l.errWrongPassword,
  };

  Future<void> _backup() async {
    final l = AppL10n.of(context);
    if (_pw.text != _pw2.text) return _snack(l.passwordMismatch);
    setState(() => _busy = true);
    try {
      final db = ref.read(databaseProvider);
      final ctl = ref.read(dbControlProvider);
      final now = DateTime.now();
      final tmp = await getTemporaryDirectory();
      final out = p.join(tmp.path, backupFileName(now));
      await createBackup(db, outPath: out, deviceKey: ctl.deviceKey, password: _pw.text);
      if (!mounted) return;
      final box = context.findRenderObject() as RenderBox?;
      final r = await SharePlus.instance.share(
        ShareParams(
          files: [XFile(out, mimeType: 'application/octet-stream')],
          subject: 'Túi Ấm',
          sharePositionOrigin: box == null ? null : box.localToGlobal(Offset.zero) & box.size,
        ),
      );
      if (r.status != ShareResultStatus.dismissed) {
        await db.setSetting(lastBackupKey, now.toIso8601String());
        if (mounted) setState(() => _last = now);
      }
      _pw.clear();
      _pw2.clear();
    } catch (e) {
      if (mounted) _snack('$e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _restore() async {
    final l = AppL10n.of(context);
    final ctl = ref.read(dbControlProvider);
    final picked = await FilePicker.pickFiles(type: FileType.any);
    if (picked.isEmpty || !mounted) return;
    // Android trả content:// nên chép tệp vào thư mục tạm của app rồi mới mở.
    final tmp = await getTemporaryDirectory();
    final path = p.join(tmp.path, 'khoi_phuc.$backupExtension');
    await File(path).writeAsBytes(await picked.single.readAsBytes(), flush: true);
    if (!mounted) return;
    final pw = TextEditingController();
    final password = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.restorePasswordAsk),
        content: TextField(controller: pw, obscureText: true, autofocus: true),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.cancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, pw.text), child: Text(l.restoreDo)),
        ],
      ),
    );
    if (password == null || password.isEmpty || !mounted) return;
    BackupInfo info;
    try {
      info = inspectBackup(path, password);
    } catch (e) {
      return _snack(_err(l, e));
    }
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.restoreTitle),
        content: Text(l.restoreConfirm(info.transactions, info.lastAt == null ? '—' : fmtDate(info.lastAt!))),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.cancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l.restoreDo)),
        ],
      ),
    );
    if (!mounted || ok != true || ctl.restoreFrom == null || ctl.dbPath == null) return;
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final staging = '${ctl.dbPath}.staging';
      await stageRestore(path, password, stagingPath: staging, deviceKey: ctl.deviceKey);
      await ctl.restoreFrom!(staging);
      messenger.showSnackBar(SnackBar(content: Text(l.restoreDone)));
    } catch (e) {
      if (mounted) _snack(_err(l, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.colors;
    final canBackup = !_busy && _pw.text.length >= minPasswordLength && _pw2.text.isNotEmpty;
    return Scaffold(
      appBar: AppBar(title: Text(l.backupTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(l.backupIntro),
            const SizedBox(height: 8),
            Text(
              _last == null ? l.neverBackup : l.lastBackup(fmtDate(_last!)),
              style: TextStyle(fontWeight: FontWeight.w700, color: _last == null ? c.chi : c.thu),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _pw,
              obscureText: true,
              decoration: InputDecoration(labelText: l.backupPassword),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _pw2,
              obscureText: true,
              decoration: InputDecoration(labelText: l.backupPassword2),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: canBackup ? _backup : null,
              icon: const Icon(Icons.ios_share),
              label: Text(l.createBackup),
            ),
            const SizedBox(height: 8),
            Text(l.shareFamily, style: Theme.of(context).textTheme.bodySmall),
            const Divider(height: 40),
            Text(l.restoreTitle, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _busy ? null : _restore,
              icon: const Icon(Icons.restore),
              label: Text(l.restorePick),
            ),
            if (_busy)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Center(child: CircularProgressIndicator()),
              ),
          ],
        ),
      ),
    );
  }
}

/// Đã quá 30 ngày (hoặc chưa lần nào) kể từ lần sao lưu cuối, và đã có từ 20 khoản.
bool needsBackupReminder(String? lastIso, int txCount, DateTime now) {
  if (txCount < 20) return false;
  final last = lastIso == null ? null : DateTime.tryParse(lastIso);
  return last == null || now.difference(last).inDays >= 30;
}
