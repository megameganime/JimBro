import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jim_bro/local_storage/database.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/main.dart';
import 'package:jim_bro/services/files.dart';

import '../helpers.dart';

void main() {
  setUpAll(loadFonts);
  setUp(useEmptyApp);
  FakeFiles files() => Files.instance as FakeFiles;

  testWidgets('data that cannot be opened is explained, can be copied, and is tried again', (tester) async {
    final file = aDatabaseFile();
    useDatabase(file);
    await StorageService.finishSetup();
    await AppDatabase.reopen();
    final healthy = file.readAsBytesSync();
    file.writeAsStringSync('not a database, ' * 500);
    useDatabase(file);
    AppDatabase.readFile = () async => file.readAsBytesSync();

    await startApp(tester, app: await MyApp.open());
    expect(find.text("Your data can't be opened"), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    await tap(tester, find.text('Try again'));
    expect(find.textContaining('file is not a database'), findsOneWidget);
    await tap(tester, find.text('Save a copy'));
    expect(files().saved['jimbro.sqlite'], file.readAsBytesSync());
    expect(find.text('File saved.'), findsOneWidget);
    AppDatabase.readFile = () async => null;
    await tap(tester, find.text('Save a copy'));
    expect(find.text('There is no file on this device.'), findsOneWidget);
    expect(file.readAsStringSync(), startsWith('not a database'), reason: 'nothing changes it');

    await AppDatabase.reopen();
    file.writeAsBytesSync(healthy);
    await tap(tester, find.text('Try again'));
    expect(find.text('Calories eaten'), findsOneWidget);
    expect(find.byType(BackButton), findsNothing);
  });

  testWidgets('a database that is only damaged in parts is noticed too', (tester) async {
    await AppDatabase.instance.customStatement('DROP TABLE settings');
    await startApp(tester);
    expect(find.text("Your data can't be opened"), findsOneWidget);
  });

  testWidgets('data from a newer version asks for an update', (tester) async {
    final file = aDatabaseFile();
    useDatabase(file);
    await StorageService.finishSetup();
    await AppDatabase.reopen();
    useDatabase(file, setup: ['PRAGMA user_version = ${AppDatabase.instance.schemaVersion + 1}']);

    await startApp(tester, app: await MyApp.open());
    expect(find.text('JimBro is too old'), findsOneWidget);
    expect(find.text('Try again'), findsNothing);
    await tap(tester, find.text('Update'));
    expect(find.text('There is no newer version yet.'), findsOneWidget);
    publish(null, status: 500);
    await tap(tester, find.text('Update'));
    expect(find.text('The website has a problem. Try again later.'), findsOneWidget);
    publish('99.0.0');
    await tap(tester, find.text('Update'));
    expect(find.text('New version 99.0.0'), findsOneWidget);
  });

  testWidgets('what nobody noticed is said once', (tester) async {
    await startApp(tester);
    noticeProblem(StateError('something else'));
    await tester.pumpAndSettle();
    expect(find.text('Not saved'), findsNothing);

    Future<void> failToSave() async {
      try {
        await StorageService.setDarkMode(false);
        fail('it was saved');
      } catch (error) {
        noticeProblem(error);
      }
    }

    await refuseToSave(true);
    for (var i = 0; i < 2; i++) {
      await failToSave();
    }
    await tester.pumpAndSettle();
    await tap(tester, find.text('OK'));
    expect(find.text('Not saved'), findsNothing);
    await failToSave();
    await tester.pumpAndSettle();
    expect(find.text('Not saved'), findsOneWidget, reason: 'again for the next one');
  });
}
