import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jim_bro/local_storage/photo_database.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/logic/formats.dart';
import 'package:jim_bro/models/body_profile.dart';
import 'package:jim_bro/models/measurement.dart';
import 'package:jim_bro/models/weight_unit.dart';
import 'package:jim_bro/services/files.dart';
import 'package:jim_bro/services/photo_picker.dart';

import '../helpers.dart';

void main() {
  setUpAll(loadFonts);
  setUp(useEmptyApp);

  Future<void> open(WidgetTester tester) async {
    await startApp(tester);
    await tap(tester, find.text('Stats'));
    await tap(tester, find.text('Measurements'));
  }

  test('the body details show the latest of each, and removing one brings back the one before', () async {
    await StorageService.saveMeasurement(Measurement(daysAgo(60), const {BodyMeasure.waist: 90, BodyMeasure.neck: 38}));
    await StorageService.saveMeasurement(Measurement(daysAgo(30), const {BodyMeasure.waist: 87}));
    var profile = await StorageService.getProfile();
    expect([profile.waistCm, profile.neckCm], [87, 38]);

    // one new value in the body details is a new entry with only that value
    await StorageService.saveProfile(const BodyProfile(heightCm: 180, waistCm: 87, neckCm: 37));
    final entries = await StorageService.getMeasurements();
    expect(entries, hasLength(3));
    expect(entries.last.values, {BodyMeasure.neck: 37});

    await StorageService.saveProfile(const BodyProfile(heightCm: 180, neckCm: 37));
    profile = await StorageService.getProfile();
    expect([profile.waistCm, profile.heightCm], [90, 180]);
    expect(await StorageService.getMeasurements(), hasLength(2));
  });

  testWidgets('measurements are added, compared, changed and deleted', (tester) async {
    await StorageService.saveMeasurement(Measurement(daysAgo(40), const {BodyMeasure.waist: 90, BodyMeasure.bodyFat: 22}));
    await open(tester);
    expect(find.text('90.0'), findsWidgets);
    await tap(tester, find.byTooltip('Add measurements'));
    await tap(tester, find.text('Save'));
    expect(find.text('Enter at least one.'), findsOneWidget);
    await type(tester, field('Waist (cm)'), '1');
    await tap(tester, find.text('Save'));
    expect(find.text('Check this number'), findsOneWidget);
    await type(tester, field('Waist (cm)'), '86.5');
    await tap(tester, find.text('Save'));
    expect(find.text('−3.5 cm since ${Formats.date(daysAgo(40))}'), findsOneWidget);
    await tap(tester, find.widgetWithText(ChoiceChip, 'Body fat'));
    expect(find.text('22.0'), findsWidgets);

    await tap(tester, find.text('Waist 86.5 cm'));
    await type(tester, field('Hips (cm)'), '100');
    await type(tester, field('Waist (cm)'), '');
    await tap(tester, find.text('Save'));
    expect(find.text('Hips 100.0 cm'), findsOneWidget);
    await tap(tester, find.byTooltip('Delete ${Formats.date(daysAgo(0))}'));
    expect(find.text('Hips 100.0 cm'), findsNothing);
    await tap(tester, find.text('Undo'));
    expect(find.text('Hips 100.0 cm'), findsOneWidget);

    await tap(tester, find.byTooltip('Reminder to measure'));
    await tap(tester, find.text('Four weeks after the last time'));
    await tap(tester, find.text('Done'));
    expect((await StorageService.getReminders()).measure, 8 * 60);
  });

  testWidgets('people who use pounds measure in inches', (tester) async {
    await StorageService.setUnit(WeightUnit.lb);
    await open(tester);
    await tap(tester, find.byTooltip('Add measurements'));
    await type(tester, field('Waist (in)'), '33.5');
    await tap(tester, find.text('Save'));
    expect((await StorageService.getProfile()).waistCm, closeTo(85.09, 0.01));
    expect(find.text('Waist 33.5 in'), findsOneWidget);
  });

  testWidgets('photos are added and compared side by side', (tester) async {
    final photos = PhotoDatabase.instance, picker = PhotoPicker.instance as FakePhotoPicker;
    await photos.add(daysAgo(60), await aPicture(tester, Colors.red));
    await photos.add(daysAgo(30), await aPicture(tester, Colors.green));
    await open(tester);
    picker.next = await aPicture(tester, Colors.blue);
    await tap(tester, find.byTooltip('Add photo'));
    await tap(tester, find.text('Take photo'));
    await loadPictures(tester);
    expect(picker.usedCamera, isTrue);
    expect(await photos.list(), hasLength(3));

    await tap(tester, find.bySemanticsLabel(RegExp('Photo from ${RegExp.escape(Formats.date(daysAgo(60)))}')).first);
    await loadPictures(tester);
    expect(find.byType(Image), findsNWidgets(2));
    expect([find.text(Formats.date(daysAgo(60))), find.text(Formats.date(daysAgo(0)))], everyElement(findsOneWidget));
    await tap(tester, find.byTooltip('Photo after').first);
    expect(find.text(Formats.date(daysAgo(30))), findsOneWidget);
    await tap(tester, find.byTooltip('Delete photo from ${Formats.date(daysAgo(30))}'));
    expect(await photos.list(), hasLength(2));
    await tap(tester, find.text('Undo'));
    expect(await photos.list(), hasLength(3));
  });

  testWidgets('a file that is no picture is refused, and the last photo asks before it is gone', (tester) async {
    final photos = PhotoDatabase.instance, picker = PhotoPicker.instance as FakePhotoPicker;
    picker
      ..hasCamera = false
      ..next = Uint8List.fromList([1, 2, 3]);
    await open(tester);
    await tap(tester, find.byTooltip('Add photo'));
    await loadPictures(tester);
    expect(find.textContaining('can’t show this file'), findsOneWidget);
    expect(await photos.list(), isEmpty);
    picker.next = await aPicture(tester, Colors.blue);
    await tap(tester, find.byTooltip('Add photo'));
    await loadPictures(tester);
    await tap(tester, find.bySemanticsLabel(RegExp('Photo from')).first);
    await tap(tester, find.byTooltip('Delete photo from ${Formats.date(daysAgo(0))}'));
    await tap(tester, find.text('Delete'));
    expect(find.text('Measurements'), findsOneWidget);
    expect(await photos.list(), isEmpty);
  });

  testWidgets('there are no photos for young people', (tester) async {
    await StorageService.saveProfile(BodyProfile(birthDate: DateTime(DateTime.now().year - 15)));
    await open(tester);
    expect(find.byTooltip('Add measurements'), findsOneWidget);
    expect(find.text('Photos'), findsNothing);
  });

  testWidgets('a backup asks whether to include photos', (tester) async {
    await PhotoDatabase.instance.add(daysAgo(1), Uint8List.fromList([1, 2, 3]));
    await startApp(tester);
    await tap(tester, find.byTooltip('Settings'));
    await tester.scrollUntilVisible(find.text('Export backup'), 200, scrollable: find.byType(Scrollable).first);
    final saved = (Files.instance as FakeFiles).saved;
    await tap(tester, find.text('Export backup'));
    await tap(tester, find.text('Without photos'));
    expect(StorageService.readBackup(utf8.decode(saved.values.single)).photos, isEmpty);
    await tap(tester, find.text('Export backup'));
    await tap(tester, find.text('Include'));
    expect(StorageService.readBackup(utf8.decode(saved.values.single)).photos, hasLength(1));
  });
}
