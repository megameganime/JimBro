import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:jim_bro/local_storage/backup.dart';
import 'package:jim_bro/local_storage/photo_database.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/logic/csv.dart';
import 'package:jim_bro/logic/formats.dart';
import 'package:jim_bro/services/files.dart';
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
  if (message != null && context.mounted) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
  return isRestored;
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
  bool _isBusy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final restoredAt = await StorageService.getRestoreDate();
    if (mounted) setState(() => _restoredAt = restoredAt);
  }

  /// Does one thing at a time, and tells the user how it went.
  Future<void> _run(Future<String?> Function() action) async {
    if (_isBusy) return;
    setState(() => _isBusy = true);
    final messenger = ScaffoldMessenger.of(context);
    final message = await _tryBackup(action);
    if (mounted) setState(() => _isBusy = false);
    if (message == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  static String get _today => StorageService.dayKey(DateTime.now());

  Future<String?> _export() async {
    final photos = (await PhotoDatabase.instance.list()).length;
    final withPhotos = photos == 0 ? false : await _askForPhotos(photos);
    if (withPhotos == null) return null;
    final bytes = utf8.encode(await StorageService.exportBackup(withPhotos: withPhotos));
    final saved = await Files.instance.save('jimbro-$_today.json', bytes, mimeType: 'application/json');
    return saved ? "Backup saved. It isn't encrypted, so keep it private." : null;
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

  /// Whether the backup should have the photos too, or null to cancel.
  Future<bool?> _askForPhotos(int count) {
    if (!mounted) return Future.value();
    return showGlassDialog<bool>(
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
  }

  @override
  Widget build(BuildContext context) {
    return TileList([
      ListTile(
        leading: tileIcon(context, Icons.save_alt),
        title: const Text('Export backup'),
        onTap: _isBusy ? null : () => _run(_export),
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
