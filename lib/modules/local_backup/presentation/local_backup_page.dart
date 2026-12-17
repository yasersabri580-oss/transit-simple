import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/local_backup_service.dart';
import '../data/google_drive_backup_service.dart';
import 'local_backup_cubit.dart';
import 'google_drive_backup_cubit.dart';
import 'backup_strings.dart';

class LocalBackupPage extends StatefulWidget {
  const LocalBackupPage({super.key, required this.service, required this.driveService});
  final LocalBackupService service;
  final GoogleDriveBackupService driveService;
  @override
  State<LocalBackupPage> createState() => _LocalBackupPageState();
}
class _LocalBackupPageState extends State<LocalBackupPage> {
  late final local = LocalBackupCubit(widget.service)..load();
  late final drive = GoogleDriveBackupCubit(widget.driveService);
  bool cloud = false;
  final password = TextEditingController(), confirmation = TextEditingController();
  @override
  void dispose() { password.clear(); confirmation.clear(); password.dispose(); confirmation.dispose(); local.close(); drive.close(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    final s = BackupStrings(Localizations.localeOf(context).languageCode);
    return BlocBuilder<LocalBackupCubit, LocalBackupState>(bloc: local, builder: (context, l) =>
      BlocBuilder<GoogleDriveBackupCubit, GoogleDriveBackupState>(bloc: drive, builder: (context, d) {
        final busy = l.busy || d.busy;
        final encrypted = cloud || l.encrypted;
        void clear() { password.clear(); confirmation.clear(); }
        Future<void> create() async {
          final secret = password.text;
          if (encrypted && (secret.runes.length < 12 || secret != confirmation.text)) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(secret.runes.length < 12 ? s.minimum : s.mismatch)));
            return;
          }
          clear();
          if (cloud) { await drive.create(secret); } else { await local.create(encrypted ? secret : null); }
        }
        return Directionality(textDirection: TextDirection.rtl, child: PopScope(canPop: !busy,
          child: Scaffold(appBar: AppBar(title: Text(s.title)), body: ListView(padding: const EdgeInsets.all(12), children: [
            SegmentedButton<bool>(segments: [
              ButtonSegment(value: false, label: Text(s.t('Local','محلی','محلي'))),
              ButtonSegment(value: true, label: Text(s.t('Google Drive','گوگل درایو','ګوګل ډرایو'))),
            ], selected: {cloud}, onSelectionChanged: busy ? null : (v) {
              clear(); setState(() => cloud = v.first); if (cloud) drive.load();
            }),
            if (!cloud) ...[
              ListTile(title: Text(s.destination), subtitle: Text(l.destination?.label ?? '—'),
                trailing: TextButton(onPressed: busy ? null : local.choose, child: Text(s.choose))),
              SwitchListTile(title: Text(s.encrypt), value: l.encrypted,
                onChanged: busy ? null : (v) { clear(); local.encryption(v); }),
              if (!encrypted) Text(s.unencrypted),
            ] else ...[
              ListTile(title: Text(d.email ?? 'Google Drive'), trailing: TextButton(
                onPressed: busy ? null : d.email == null ? drive.connect : drive.disconnect,
                child: Text(d.email == null ? s.t('Connect','اتصال','نښلول') : s.t('Disconnect','قطع اتصال','پرېکول')))),
            ],
            if (encrypted) ...[
              TextField(controller: password, enabled: !busy, obscureText: true, autocorrect: false, enableSuggestions: false,
                decoration: InputDecoration(labelText: s.password)),
              TextField(controller: confirmation, enabled: !busy, obscureText: true, autocorrect: false, enableSuggestions: false,
                decoration: InputDecoration(labelText: s.confirm)),
              Text(s.passwordHelp),
            ],
            if (busy) const LinearProgressIndicator(),
            if (!cloud && l.error != null) Text(s.error(l.error!)),
            if (cloud && d.error != null) Text(s.driveError(d.error!)),
            FilledButton.icon(onPressed: busy || (cloud && d.email == null) ? null : create,
              icon: const Icon(Icons.save_alt), label: Text(s.create)),
            if (!cloud && l.saved != null) ...[
              Text(s.success), SelectableText(l.saved!.filename),
              TextButton(onPressed: busy ? null : local.locate, child: Text(s.locate)),
            ],
            if (cloud && d.saved != null) Text(d.saved!.filename),
            if (cloud && d.downloaded) Text(s.driveDownloaded),
            if (cloud && d.email != null) ...[
              TextButton(onPressed: busy ? null : drive.refresh, child: Text(s.t('Refresh','تازه‌سازی','تازه کول'))),
              for (final file in d.files) ListTile(title: Text(file.name), subtitle: Text('${file.size} bytes'),
                trailing: IconButton(icon: const Icon(Icons.download), onPressed: busy ? null : () => drive.download(file))),
            ],
          ]))));
      }));
  }
}
