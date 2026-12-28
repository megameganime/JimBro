import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/logic/formats.dart';
import 'package:jim_bro/services/auto_backup.dart';
import 'package:jim_bro/services/backup_folder.dart';
import 'package:jim_bro/services/files.dart';
import 'package:jim_bro/widgets/weight_chart.dart' show WeightEntry;

import '../helpers.dart';

void main() {
  setUpAll(loadFonts);
  setUp(() async {
    useEmptyApp();
    await StorageService.upsertDatedWeight(WeightEntry(daysAgo(40), 80));
  });

  FakeFolders folders() => BackupFolder.instance as FakeFolders;
  final none = find.text('There is no backup of your data yet.');

  testWidgets('the home page offers a weekly backup', (tester) async {
    await startApp(tester);
    expect(none, findsOneWidget);
    await tap(tester, find.text('Back up'));
    expect(find.textContaining("aren't encrypted"), findsOneWidget);
    folders().chosen = null;
    await tap(tester, find.text('Choose folder'));
    expect(none, findsOneWidget, reason: 'cancelled');
    folders().chosen = (location: '/cloud', name: 'Cloud');
    await tap(tester, find.text('Back up'));
    await tap(tester, find.text('Choose folder'));
    expect(find.text('Backup saved in Cloud.'), findsOneWidget);
    expect(none, findsNothing);
    expect(folders().files['/cloud'], hasLength(1));
  });

  testWidgets('or only one', (tester) async {
    await startApp(tester);
    await tap(tester, find.text('Back up'));
    await tap(tester, find.text('Only once'));
    expect((Files.instance as FakeFiles).saved, hasLength(1));
    expect(none, findsNothing);
    expect((await StorageService.getBackupStatus()).folder, isNull);
  });

  testWidgets('where there are no folders, it saves a file', (tester) async {
    folders().isSupported = false;
    await startApp(tester);
    await tap(tester, find.text('Back up'));
    expect((Files.instance as FakeFiles).saved, hasLength(1));
    await tap(tester, find.byTooltip('Settings'));
    expect(find.text('Weekly backup'), findsNothing);
    expect(find.text('Last backup: ${Formats.date(daysAgo(0))}'), findsOneWidget);
  });

  testWidgets('it can wait or stay away for good', (tester) async {
    await startApp(tester);
    await tap(tester, find.text('Not now'));
    expect(none, findsNothing);
    AutoBackup.clock = () => daysAgo(-31);
    addTearDown(() => AutoBackup.clock = DateTime.now);
    await tap(tester, find.text('Stats'));
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tap(tester, find.text('Never'));
    expect(none, findsNothing);
    await tap(tester, find.byTooltip('Settings'));
    final reminder = find.widgetWithText(SwitchListTile, 'Backup reminder');
    expect(tester.widget<SwitchListTile>(reminder).value, isFalse);
    await tap(tester, reminder);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(none, findsOneWidget);
  });

  testWidgets('a backup that did not work is shown until it does', (tester) async {
    await AutoBackup.instance.use((location: '/cloud', name: 'Cloud'));
    await startApp(tester);
    final problem = find.text("The weekly backup in Cloud didn't work.");
    expect(problem, findsNothing);
    folders().isGone = true;
    await AutoBackup.instance.save();
    await tester.pumpAndSettle();
    expect(problem, findsOneWidget);
    await tap(tester, find.text('Try again'));
    expect(problem, findsOneWidget);
    await tap(tester, find.byTooltip('Settings'));
    expect(find.text("Didn't work in Cloud"), findsOneWidget);
    folders().isGone = false;
    await tap(tester, find.text('Weekly backup'));
    await tap(tester, find.text('Save now'));
    expect(find.text('In Cloud, last on ${Formats.date(daysAgo(0))}'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(problem, findsNothing);
  });

  testWidgets('the folder can be changed and turned off in the settings', (tester) async {
    await startApp(tester);
    await tap(tester, find.byTooltip('Settings'));
    await tap(tester, find.text('Weekly backup'));
    await tap(tester, find.text('Choose folder'));
    expect(find.textContaining('In Backups, last on'), findsOneWidget);
    expect(find.text('Backup reminder'), findsNothing, reason: 'nobody needs it now');
    folders().chosen = (location: '/other', name: 'Other');
    await tap(tester, find.text('Weekly backup'));
    await tap(tester, find.text('Other folder'));
    await tap(tester, find.text('Choose folder'));
    expect(find.textContaining('In Other, last on'), findsOneWidget);
    await tap(tester, find.text('Weekly backup'));
    await tap(tester, find.text('Turn off'));
    expect(find.textContaining('In Other'), findsNothing);
    expect(find.text('Backup reminder'), findsOneWidget);
  });
}
