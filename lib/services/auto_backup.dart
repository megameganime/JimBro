import 'dart:async';
import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/services/backup_folder.dart';

/// Saves a backup every week in the folder the user chose, and knows when to remind them if they
/// didn't choose any. Tells its listeners when something in it changed.
class AutoBackup extends ChangeNotifier {
  /// The one used by the whole app.
  static AutoBackup instance = AutoBackup();

  /// Tests replace it to let time pass.
  static DateTime Function() clock = DateTime.now;

  /// How many files stay in the folder.
  static const kept = 5;

  AppLifecycleListener? _listener;
  Future<bool>? _running;

  /// Looks now and each time the user comes back whether one is due.
  Future<void> start() async {
    _listener ??= AppLifecycleListener(onResume: update);
    unawaited(_keepData()); // the browser may ask the user
    await update();
  }

  static Future<void> _keepData() async {
    try {
      if (await StorageService.getFirstDay() != null) await BackupFolder.instance.keepData();
    } catch (error) {
      debugPrint('The browser may delete the data: $error');
    }
  }

  /// Saves a backup if the last one is a week old and there is something new.
  Future<void> update() async {
    try {
      final status = await StorageService.getBackupStatus();
      if (!status.isDue(clock())) return;
      if (!status.failed && await StorageService.getFingerprint() == status.folderContent) return;
      await save();
    } catch (error) {
      debugPrint('No backup made: $error');
    }
  }

  /// Saves one in the folder now. Returns whether that worked.
  Future<bool> save() => _running ??= _save().whenComplete(() => _running = null);

  Future<bool> _save() async {
    final folder = (await StorageService.getBackupStatus()).folder;
    if (folder == null) return false;
    var isSaved = false;
    try {
      final now = clock(), day = StorageService.dayKey(now), content = await StorageService.getFingerprint();
      final bytes = utf8.encode(await StorageService.exportBackup());
      await BackupFolder.instance.write(folder.location, 'jimbro-$day-${folder.tag}.json', bytes);
      isSaved = true;
      await StorageService.saveBackupDone(now, content, inFolder: true);
      await _deleteOld(folder.location, folder.tag);
    } catch (error) {
      debugPrint('Backup not saved: $error');
      if (!isSaved) await StorageService.saveBackupFailed();
    }
    notifyListeners();
    return isSaved;
  }

  /// Keeps the newest files of this device. All others in the folder belong to someone else.
  static Future<void> _deleteOld(String location, String tag) async {
    final own = RegExp('^jimbro-\\d{4}-\\d\\d-\\d\\d-$tag\\.json\$');
    final names = (await BackupFolder.instance.list(location)).where(own.hasMatch).toList()..sort();
    for (final name in names.take(names.length < kept ? 0 : names.length - kept)) {
      await BackupFolder.instance.delete(location, name);
    }
  }

  /// Saves a backup in [folder] now and every week. When that doesn't work, the folder from before is
  /// used again. Returns whether it worked.
  Future<bool> use(({String location, String name}) folder) async {
    final before = (await StorageService.getBackupStatus()).folder;
    await StorageService.saveBackupFolder(folder);
    final works = await save();
    if (!works) await StorageService.saveBackupFolder(before == null ? null : (location: before.location, name: before.name));
    final unused = works ? before?.location : folder.location;
    if (unused != null && before?.location != folder.location) await _leave(unused);
    if (!works) notifyListeners();
    return works;
  }

  Future<void> turnOff() async {
    final before = (await StorageService.getBackupStatus()).folder;
    await StorageService.saveBackupFolder(null);
    if (before != null) await _leave(before.location);
    notifyListeners();
  }

  static Future<void> _leave(String location) async {
    try {
      await BackupFolder.instance.leave(location);
    } catch (error) {
      debugPrint('Access to the folder not given back: $error');
    }
  }

  /// Whether there was no backup for a month although there is something new.
  Future<bool> shouldRemind() async {
    final status = await StorageService.getBackupStatus();
    return status.mayRemind(clock(), await StorageService.getFirstDay()) &&
        await StorageService.getFingerprint() != status.content;
  }

  /// Leaves the user alone for another month.
  Future<void> remindLater() => StorageService.saveBackupReminded(clock());
}
