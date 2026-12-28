import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:jim_bro/local_storage/database.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/models/backup_status.dart';
import 'package:jim_bro/services/auto_backup.dart';
import 'package:jim_bro/services/backup_folder.dart';
import 'package:jim_bro/services/backup_folder_io.dart';
import 'package:jim_bro/widgets/weight_chart.dart' show WeightEntry;

import '../helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(useEmptyApp);
  tearDown(() {
    AutoBackup.clock = DateTime.now;
    return AppDatabase.instance.close();
  });

  FakeFolders folders() => BackupFolder.instance as FakeFolders;
  Map<String, List<int>> files() => folders().files['/backups'] ?? {};
  Future<void> weigh(double weight, [int days = 0]) => StorageService.upsertDatedWeight(WeightEntry(daysAgo(days), weight));
  Future<bool> use([String location = '/backups']) => AutoBackup.instance.use((location: location, name: 'Backups'));

  /// Opens the app [days] from today.
  Future<void> openIn(int days) {
    AutoBackup.clock = () => daysAgo(-days);
    return AutoBackup.instance.update();
  }

  group('in a folder', () {
    test('one is saved right away, then every week with something new, and it can be restored', () async {
      await weigh(80);
      AutoBackup.clock = () => daysAgo(0);
      expect(await use(), isTrue);
      expect(files(), hasLength(1));
      await weigh(81, 1);
      await openIn(6);
      expect(files(), hasLength(1));
      await openIn(7);
      expect(files(), hasLength(2));
      final newest = (files().keys.toList()..sort()).last;
      expect(newest, startsWith('jimbro-${StorageService.dayKey(daysAgo(-7))}-'));

      await StorageService.clearAll();
      await StorageService.restoreBackup(StorageService.readBackup(utf8.decode(files()[newest]!)));
      expect((await StorageService.getWeights()).map((entry) => entry.weight), [81, 80]);
    });

    test('nothing new needs no backup, whatever other apps counted', () async {
      await weigh(80);
      AutoBackup.clock = () => daysAgo(0);
      await use();
      await StorageService.saveHealthData(steps: {dayBefore(1): 9000});
      await StorageService.saveUpdateCheck();
      await openIn(30);
      expect(files(), hasLength(1));
      await StorageService.savePinnedNote('Bench', 'Seat on 4');
      await openIn(31);
      expect(files(), hasLength(2));
    });

    test('only the last few are kept, and nothing else is deleted', () async {
      const others = ['jimbro-2020-01-01.json', 'jimbro-2020-01-01-abcdef.json', 'photo.jpg', 'jimbro-2020-01-01-abcdef.json.part'];
      folders().files['/backups'] = {for (final name in others) name: utf8.encode(name)};
      AutoBackup.clock = () => daysAgo(0);
      await use();
      for (var week = 1; week <= 8; week++) {
        await weigh(80 + week / 10);
        await openIn(week * 7);
      }
      expect(files().keys, containsAll(others));
      final own = files().keys.where((name) => !others.contains(name)).toList()..sort();
      expect(own, hasLength(AutoBackup.kept));
      expect(own.first, contains(StorageService.dayKey(daysAgo(-28))));
    });

    test('a failure is remembered and tried again until it works', () async {
      await weigh(80);
      AutoBackup.clock = () => daysAgo(0);
      await use();
      await weigh(81);
      folders().isGone = true;
      await openIn(7);
      expect((await StorageService.getBackupStatus()).failed, isTrue);
      expect(files(), hasLength(1));
      folders().isGone = false;
      await openIn(7);
      final status = await StorageService.getBackupStatus();
      expect([status.failed, files().length], [false, 2]);
    });

    test('that cannot be used is not taken, and the one from before stays', () async {
      await use();
      final tag = (await StorageService.getBackupStatus()).folder!.tag;
      folders().isGone = true;
      expect(await use('/other'), isFalse);
      var folder = (await StorageService.getBackupStatus()).folder!;
      expect([folder.location, folder.tag, folders().left], ['/backups', tag, ['/other']]);
      folders().isGone = false;
      expect(await use('/other'), isTrue);
      folder = (await StorageService.getBackupStatus()).folder!;
      expect([folder.location, folder.tag, folders().left.last], ['/other', tag, '/backups']);
      await AutoBackup.instance.turnOff();
      expect((await StorageService.getBackupStatus()).folder, isNull);
      expect(folders().left.last, '/other');
    });

    test('another device does not get the folder with the data', () async {
      await use();
      await weigh(80);
      final backup = await StorageService.exportBackup();
      expect(backup, isNot(contains('/backups')));
      // restoring on this one keeps it
      await StorageService.restoreBackup(StorageService.readBackup(backup));
      expect((await StorageService.getBackupStatus()).folder?.location, '/backups');
      await StorageService.undoRestore();
      expect((await StorageService.getBackupStatus()).folder?.location, '/backups');
    });
  });

  test('works with a real folder', () async {
    final folder = Directory.systemTemp.createTempSync('jimbro backups é');
    addTearDown(() => folder.deleteSync(recursive: true));
    BackupFolder.instance = const DeviceFolder();
    await weigh(80);
    AutoBackup.clock = () => daysAgo(0);
    expect(await use(folder.path), isTrue);
    expect(await use(folder.path), isTrue, reason: 'replaces the one from today');
    final file = folder.listSync().single as File;
    expect(StorageService.readBackup(file.readAsStringSync()).weights, 1);
    expect(await const DeviceFolder().list(folder.path), [file.uri.pathSegments.last]);
    for (var week = 1; week <= 6; week++) {
      await weigh(80 + week / 10);
      await openIn(week * 7);
    }
    expect(folder.listSync(), hasLength(AutoBackup.kept));
    expect(await use('${folder.path}/missing'), isFalse);
    expect((await StorageService.getBackupStatus()).folder?.location, folder.path);
  }, skip: !(Platform.isWindows || Platform.isLinux));

  group('a reminder', () {
    Future<bool> remindsIn(int days) {
      AutoBackup.clock = () => daysAgo(-days);
      return AutoBackup.instance.shouldRemind();
    }

    test('comes after a month of data without any backup, and only once a month', () async {
      expect(await remindsIn(0), isFalse, reason: 'there is nothing to lose');
      await weigh(80);
      expect([await remindsIn(29), await remindsIn(30)], [false, true]);
      await AutoBackup.instance.remindLater();
      expect([await remindsIn(59), await remindsIn(60)], [false, true]);
      await StorageService.setBackupReminder(false);
      expect(await remindsIn(400), isFalse);
    });

    test('needs something new since the last backup', () async {
      await weigh(80, 50);
      await StorageService.saveBackupDone(daysAgo(0), await StorageService.getFingerprint());
      expect(await remindsIn(90), isFalse);
      await weigh(81);
      expect([await remindsIn(29), await remindsIn(30)], [false, true]);
    });

    test('does not come after everything was restored from a file', () async {
      await weigh(80, 90);
      final backup = await StorageService.exportBackup();
      expect(await remindsIn(0), isTrue);
      await StorageService.clearAll();
      await StorageService.restoreBackup(StorageService.readBackup(backup));
      expect(await remindsIn(0), isFalse);
    });

    test('is not needed with a folder', () async {
      await weigh(80, 90);
      await use();
      expect(await remindsIn(90), isFalse);
    });
  });

  test('a wrong clock does not stop the backups for years', () {
    final now = DateTime(2026, 12, 28);
    BackupStatus status(DateTime saved) => BackupStatus(folder: (location: '', name: '', tag: ''), folderSavedAt: saved);
    expect(status(DateTime(2031)).isDue(now), isTrue);
    expect(status(now.add(const Duration(hours: 2))).isDue(now), isFalse);
  });
}
