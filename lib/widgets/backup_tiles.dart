import 'dart:convert';

import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/material.dart';
import 'package:jim_bro/local_storage/backup.dart';
import 'package:jim_bro/local_storage/photo_database.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/logic/csv.dart';
import 'package:jim_bro/logic/formats.dart';
import 'package:jim_bro/models/backup_status.dart';
import 'package:jim_bro/services/auto_backup.dart';
import 'package:jim_bro/services/backup_folder.dart';
import 'package:jim_bro/services/files.dart';
import 'package:jim_bro/theme/theme.dart';
import 'package:jim_bro/widgets/glass.dart';
import 'package:jim_bro/widgets/menu.dart';

/// Runs [action], and returns what to tell the user about it.
Future<String?> _tryBackup(Future<String?> Function() action) async {
  try {
    return await action();
  } on BackupException catch (error) {
    return error.message;
  } catch (error) {
    debugPrint('Backup failed: $error');
    return "That didn't work. Try another folder or file.";
  }
}

/// Lets the user choose a backup and replaces everything with it. Returns whether that was done.
Future<bool> openBackup(BuildContext context) async {
  var isRestored = false;
  final message = await _tryBackup(() async {
    isRestored = await _openBackup(context, undoHint: false);
    return null;
  });
  if (message != null && context.mounted) _tell(ScaffoldMessenger.of(context), message);
  return isRestored;
}

void _tell(ScaffoldMessengerState messenger, String message) => messenger
  ..hideCurrentSnackBar()
  ..showSnackBar(SnackBar(content: Text(message)));

String get _today => StorageService.dayKey(DateTime.now());

/// Lets the user save everything in a file. Returns what to tell them, or null if they cancel.
Future<String?> _export(BuildContext context) async {
  final photos = (await PhotoDatabase.instance.list()).length;
  if (!context.mounted) return null;
  final withPhotos = photos == 0 ? false : await _askForPhotos(context, photos);
  if (withPhotos == null) return null;
  final content = await StorageService.getFingerprint();
  final bytes = utf8.encode(await StorageService.exportBackup(withPhotos: withPhotos));
  if (!await Files.instance.save('jimbro-$_today.json', bytes, mimeType: 'application/json')) return null;
  await StorageService.saveBackupDone(DateTime.now(), content);
  return "Backup saved. It isn't encrypted, so keep it private.";
}

/// Whether the backup should have the photos too, or null to cancel.
Future<bool?> _askForPhotos(BuildContext context, int count) => showGlassDialog<bool>(
      context: context,
      builder: (ctx) => GlassDialog(
        title: const Text('Include photos?'),
        content: Text('Whoever opens the file can see your ${_count(count, 'photo')}.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Without photos')),
          ElevatedButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Include')),
        ],
      ),
    );

/// Lets the user choose the folder for a backup every week. Returns what to tell them, or null if they
/// cancel. With [offerOnce], they can also save a single one.
Future<String?> _chooseFolder(BuildContext context, {bool offerOnce = false}) async {
  final hasPhotos = (await PhotoDatabase.instance.list()).isNotEmpty;
  if (!context.mounted) return null;
  final example = defaultTargetPlatform == TargetPlatform.windows ? ', such as OneDrive' : '';
  final weekly = await showGlassDialog<bool>(
    context: context,
    builder: (ctx) => GlassDialog(
      title: const Text('Weekly backup'),
      content: Text(
        'JimBro saves a backup in a folder of your choice every week and keeps the last ${AutoBackup.kept}. '
        "If the folder is synced$example, they're safe even when this device breaks.\n\n"
        "Backups aren't encrypted${hasPhotos ? ', and these have no photos in them' : ''}.",
      ),
      actions: [
        if (offerOnce)
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Only once'))
        else
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
        ElevatedButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Choose folder')),
      ],
    ),
  );
  if (weekly == null || !context.mounted) return null;
  if (!weekly) return _export(context);
  final folder = await BackupFolder.instance.choose();
  if (folder == null) return null;
  return await AutoBackup.instance.use(folder)
      ? 'Backup saved in ${folder.name}.'
      : "JimBro can't save in ${folder.name}. Try another folder.";
}

/// Says on the home page that a backup didn't work, or that there was none for a while.
class BackupHint extends StatelessWidget {
  final BackupStatus status;

  /// Called after the user did something about it.
  final Future<void> Function() onChanged;

  const BackupHint({super.key, required this.status, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final p = context.palette, folder = status.folder, savedAt = status.savedAt;
    Future<void> run(Future<String?> Function() action) async {
      final messenger = ScaffoldMessenger.of(context), message = await _tryBackup(action);
      await onChanged();
      if (message != null) _tell(messenger, message);
    }

    Widget button(String label, Future<void> Function() action) => TextButton(
          onPressed: () async {
            await action();
            await onChanged();
          },
          child: Text(label),
        );
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(folder == null ? Icons.save_alt : Icons.warning_amber, color: folder == null ? p.ink2 : p.red),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  folder != null
                      ? "The weekly backup in ${folder.name} didn't work."
                      : savedAt == null
                          ? 'There is no backup of your data yet.'
                          : 'Your last backup is from ${Formats.date(savedAt)}.',
                  style: TextStyle(fontSize: 16, color: p.ink, height: 1.4),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: folder != null
                ? [
                    button('Try again', AutoBackup.instance.save),
                    TextButton(onPressed: () => run(() => _chooseFolder(context)), child: const Text('Choose folder')),
                    button('Turn off', AutoBackup.instance.turnOff),
                  ]
                : [
                    TextButton(
                      onPressed: () => run(() => BackupFolder.instance.isSupported
                          ? _chooseFolder(context, offerOnce: true)
                          : _export(context)),
                      child: const Text('Back up'),
                    ),
                    button('Not now', AutoBackup.instance.remindLater),
                    button('Never', () => StorageService.setBackupReminder(false)),
                  ],
          ),
        ],
      ),
    );
  }
}

Future<bool> _openBackup(BuildContext context, {required bool undoHint}) async {
  final bytes = await Files.instance.open();
  if (bytes == null) return false;
  final backup = StorageService.readBackup(utf8.decode(bytes, allowMalformed: true));
  if (!context.mounted || !await _confirm(context, backup, undoHint: undoHint)) return false;
  await StorageService.restoreBackup(backup);
  return true;
}

String _count(int number, String one) => '$number ${number == 1 ? one : '${one}s'}';

Future<bool> _confirm(BuildContext context, Backup backup, {required bool undoHint}) async {
  final lastDay = backup.lastDay;
  return await showGlassDialog<bool>(
        context: context,
        builder: (ctx) => GlassDialog(
          title: const Text('Restore backup?'),
          content: Text(
            'It contains ${[
              _count(backup.workouts, 'workout'),
              if (backup.photos.isNotEmpty) _count(backup.photos.length, 'photo'),
            ].join(', ')} and ${_count(backup.weights, 'weight')}'
            '${lastDay == null ? '' : ', and the last entry is from ${Formats.date(lastDay)}'}.'
            '${undoHint ? '\n\nIt replaces everything in the app. You can undo that here.' : ''}',
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancel')),
            ElevatedButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Restore')),
          ],
        ),
      ) ??
      false;
}

/// Saves everything in one file and brings it back, on any device.
class BackupTiles extends StatefulWidget {
  /// Called when all data was replaced.
  final Future<void> Function() onRestored;

  const BackupTiles({super.key, required this.onRestored});

  @override
  State<BackupTiles> createState() => _BackupTilesState();
}

class _BackupTilesState extends State<BackupTiles> {
  DateTime? _restoredAt;
  BackupStatus _status = const BackupStatus();
  bool _isBusy = false;

  @override
  void initState() {
    super.initState();
    _load();
    AutoBackup.instance.addListener(_load);
  }

  @override
  void dispose() {
    AutoBackup.instance.removeListener(_load);
    super.dispose();
  }

  Future<void> _load() async {
    final restoredAt = await StorageService.getRestoreDate(), status = await StorageService.getBackupStatus();
    if (!mounted) return;
    setState(() {
      _restoredAt = restoredAt;
      _status = status;
    });
  }

  /// Does one thing at a time, and tells the user how it went.
  Future<void> _run(Future<String?> Function() action) async {
    if (_isBusy) return;
    setState(() => _isBusy = true);
    final messenger = ScaffoldMessenger.of(context);
    final message = await _tryBackup(action);
    await _load();
    if (mounted) setState(() => _isBusy = false);
    if (message != null) _tell(messenger, message);
  }

  Future<String?> _exportTable(String name, Future<List<List<Object?>>> Function() read) async {
    final bytes = writeCsv(await read());
    return await Files.instance.save('jimbro-$name-$_today.csv', bytes, mimeType: 'text/csv') ? 'File saved.' : null;
  }

  Future<String?> _restore() async {
    if (!await _openBackup(context, undoHint: true)) return null;
    await _finish();
    return 'Backup restored.';
  }

  Future<String?> _undo() async {
    await StorageService.undoRestore();
    await _finish();
    return 'Your earlier data is back.';
  }

  Future<void> _finish() async {
    await _load();
    await widget.onRestored();
  }

  Future<void> _setReminder(bool reminds) async {
    await StorageService.setBackupReminder(reminds);
    await _load();
  }

  Future<String?> _turnOff() async {
    await AutoBackup.instance.turnOff();
    return null;
  }

  Widget _buildWeekly() {
    final folder = _status.folder, savedAt = _status.folderSavedAt;
    return Builder(
      builder: (context) => ListTile(
        leading: tileIcon(context, Icons.event_repeat),
        title: const Text('Weekly backup'),
        subtitle: folder == null
            ? null
            : _status.failed
                ? Text("Didn't work in ${folder.name}", style: TextStyle(color: context.palette.red))
                : Text('In ${folder.name}${savedAt == null ? '' : ', last on ${Formats.date(savedAt)}'}'),
        onTap: _isBusy
            ? null
            : () async {
                if (folder == null) return _run(() => _chooseFolder(context));
                final action = await openMenu(context, [
                  PopupMenuItem(
                    value: () async => await AutoBackup.instance.save() ? 'Backup saved.' : "That didn't work. Is the folder still there?",
                    child: const Text('Save now'),
                  ),
                  PopupMenuItem(value: () => _chooseFolder(context), child: const Text('Other folder')),
                  PopupMenuItem(value: _turnOff, child: const Text('Turn off')),
                ]);
                if (action != null) await _run(action);
              },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final savedAt = _status.savedAt;
    return TileList([
      ListTile(
        leading: tileIcon(context, Icons.save_alt),
        title: const Text('Export backup'),
        subtitle: Text(savedAt == null ? 'No backup yet' : 'Last backup: ${Formats.date(savedAt)}'),
        onTap: _isBusy ? null : () => _run(() => _export(context)),
      ),
      if (BackupFolder.instance.isSupported) _buildWeekly(),
      if (_status.folder == null)
        SwitchListTile(
          secondary: tileIcon(context, Icons.notifications),
          title: const Text('Backup reminder'),
          subtitle: const Text('After a month without one'),
          value: _status.reminds,
          onChanged: _setReminder,
        ),
      ListTile(
        leading: tileIcon(context, Icons.settings_backup_restore),
        title: const Text('Restore backup'),
        onTap: _isBusy ? null : () => _run(_restore),
      ),
      if (_restoredAt case final restoredAt?)
        ListTile(
          leading: tileIcon(context, Icons.undo),
          title: const Text('Undo restore'),
          subtitle: Text('Back to the data from before ${Formats.date(restoredAt)}'),
          onTap: _isBusy ? null : () => _run(_undo),
        ),
      Builder(
        builder: (context) => ListTile(
          leading: tileIcon(context, Icons.table_chart),
          title: const Text('Export for spreadsheets'),
          onTap: _isBusy
              ? null
              : () async {
                  final export = await openMenu(context, [
                    PopupMenuItem(
                      value: () => _exportTable('workouts', StorageService.getWorkoutTable),
                      child: const Text('Workouts'),
                    ),
                    PopupMenuItem(
                      value: () => _exportTable('weights', StorageService.getWeightTable),
                      child: const Text('Weights'),
                    ),
                  ]);
                  if (export != null) await _run(export);
                },
        ),
      ),
    ]);
  }
}
