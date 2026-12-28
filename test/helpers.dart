import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart' show DateUtils;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:jim_bro/data/activities.dart';
import 'package:jim_bro/local_storage/database.dart';
import 'package:jim_bro/local_storage/photo_database.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/main.dart';
import 'package:jim_bro/models/app_release.dart';
import 'package:jim_bro/models/health_session.dart';
import 'package:jim_bro/models/workout_models.dart';
import 'package:jim_bro/services/auto_backup.dart';
import 'package:jim_bro/services/backup_folder.dart';
import 'package:jim_bro/services/barcode_scanner.dart';
import 'package:jim_bro/services/files.dart';
import 'package:jim_bro/services/health_sync.dart';
import 'package:jim_bro/services/photo_picker.dart';
import 'package:jim_bro/services/products.dart';
import 'package:jim_bro/services/reminders.dart';
import 'package:jim_bro/services/sharing.dart';
import 'package:jim_bro/services/update_installer.dart';
import 'package:jim_bro/services/updates.dart';
import 'package:jim_bro/theme/theme_provider.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../integration_test/driver.dart';

export '../integration_test/driver.dart';

/// Noon on the day [days] before today.
DateTime daysAgo(int days) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day - days, 12);
}

SetEntry aSet(double weight, int reps, [int? seconds]) => SetEntry(weightKg: weight, reps: reps, durationSeconds: seconds);

Exercise anExercise(String name, List<SetEntry> sets, {String? id}) =>
    Exercise(id: id ?? name.toLowerCase(), name: name, sets: sets);

Future<void> logWorkout(DateTime day, List<Exercise> exercises, {String? id, String? template = 'push', String? name, bool finished = false}) =>
    StorageService.saveWorkoutInstance(WorkoutInstance(
      id: id ?? 'workout-${StorageService.dayKey(day)}',
      templateId: template,
      name: name,
      date: day,
      exercises: exercises,
      finished: finished,
    ));

Future<void> savePushTemplate() => StorageService.saveWorkoutTemplate(
    WorkoutTemplate(id: 'push', name: 'Push', exerciseNames: ['Bench', 'Dips'], exerciseIds: ['bench', 'dips']));

/// Something another app recorded, [days] ago at [hour].
HealthSession aSession(
  Activity activity, {
  String? id,
  int days = 0,
  int hour = 10,
  int minutes = 30,
  int? kcal,
  bool includesRest = false,
  int? steps,
  String? otherName,
  String app = 'Samsung Health',
}) {
  final day = daysAgo(days), start = DateTime(day.year, day.month, day.day, hour);
  return HealthSession(
    id: id ?? '${activity.id}-$days-$hour-$app',
    start: start,
    end: start.add(Duration(minutes: minutes)),
    activity: activity,
    otherName: otherName,
    kcal: kcal,
    includesRest: includesRest,
    steps: steps,
    app: app,
  );
}

/// Midnight of the day [days] before today, like the days steps are counted for.
DateTime dayBefore(int days) => DateUtils.dateOnly(daysAgo(days));

/// Where the app reads what other apps recorded.
FakeHealthApps get healthApps => HealthSync.instance.apps as FakeHealthApps;

/// Downloads and installs nothing. Tests say how the download goes with [progress].
class FakeInstaller extends UpdateInstaller {
  @override
  String? fileSuffix = '.apk';
  StreamController<double> progress = StreamController();

  @override
  Stream<double> install(ReleaseFile file, http.Client client) => (progress = StreamController()).stream;

  @override
  Future<void> reload() async {}

  @override
  Future<void> cleanUp() async {}
}

/// Remembers the files that were saved, and opens [toOpen].
class FakeFiles implements Files {
  final saved = <String, Uint8List>{};
  Uint8List? toOpen;

  /// Whether the user cancels.
  bool cancels = false;

  @override
  Future<bool> save(String name, Uint8List bytes, {required String mimeType}) async {
    if (!cancels) saved[name] = bytes;
    return !cancels;
  }

  @override
  Future<Uint8List?> open() async => cancels ? null : toOpen;
}

/// Folders in memory.
class FakeFolders extends BackupFolder {
  /// The files of each folder, by its location.
  final files = <String, Map<String, Uint8List>>{};

  /// What the user chooses, or null when they cancel.
  ({String location, String name})? chosen = (location: '/backups', name: 'Backups');

  /// Whether the folders can't be found.
  bool isGone = false;

  final left = <String>[];

  Map<String, Uint8List> _open(String location) =>
      isGone ? throw const FileSystemException('gone') : files.putIfAbsent(location, () => {});

  @override
  bool isSupported = true;

  @override
  Future<({String location, String name})?> choose() async => chosen;

  @override
  Future<List<String>> list(String location) async => _open(location).keys.toList();

  @override
  Future<void> write(String location, String name, Uint8List bytes) async => _open(location)[name] = bytes;

  @override
  Future<void> delete(String location, String name) async => _open(location).remove(name);

  @override
  Future<void> leave(String location) async => left.add(location);

  @override
  Future<void> keepData() async {}
}

/// A camera that reads what a test holds in front of it.
class FakeScanner extends BarcodeScanner {
  /// Null while no camera is shown.
  ValueChanged<String>? scan;

  /// Whether the user denied access to the camera, or null when it works.
  bool? isForbidden;

  @override
  bool isAvailable = true;

  @override
  Widget build({required ValueChanged<String> onScan, required Widget Function(bool isForbidden) onError}) {
    scan = onScan;
    return isForbidden == null ? const SizedBox.expand() : onError(isForbidden!);
  }
}

/// The barcode of a jar that [answerAboutFood] knows.
const jarBarcode = '3017624010701';

/// Lets the app find a jar of nut spread, or get [status]. Returns what was asked.
List<http.Request> answerAboutFood({int status = 200, Map<String, Object?>? product}) {
  final requests = <http.Request>[];
  Products.instance = Products(connect: () => MockClient((request) async {
        requests.add(request);
        final isKnown = product != null || request.url.path.endsWith(jarBarcode);
        return http.Response.bytes(
          utf8.encode(jsonEncode({
            'status': isKnown ? 1 : 0,
            if (isKnown)
              'product': product ??
                  {
                    'product_name': 'Hazelnut spread',
                    'brands': 'Example',
                    'serving_quantity': 15,
                    'nutriments': {'energy-kcal_100g': 539, 'proteins_100g': 6.3},
                  },
          })),
          status,
        );
      }));
  return requests;
}

/// Remembers what was shared.
class FakeSharing extends Sharing {
  final texts = <String>[];
  final pictures = <String, Uint8List>{};

  @override
  bool opensApps = true;

  @override
  Future<void> text(String text, {Rect? origin}) async => texts.add(text);

  @override
  Future<bool> picture(String name, Uint8List png, {Rect? origin}) async {
    pictures[name] = png;
    return true;
  }
}

/// Hands out [next] instead of opening the camera or the gallery.
class FakePhotoPicker implements PhotoPicker {
  Uint8List? next, lost;

  /// Whether the last photo was taken with the camera.
  bool? usedCamera;

  @override
  bool hasCamera = true;

  @override
  Future<Uint8List?> pick({required bool camera}) async {
    usedCamera = camera;
    return next;
  }

  @override
  Future<Uint8List?> findLost() async => lost;
}

/// A picture in [color].
Future<Uint8List> aPicture(WidgetTester tester, ui.Color color, {int width = 90, int height = 120}) async {
  final bytes = await tester.runAsync(() async {
    final recorder = ui.PictureRecorder();
    ui.Canvas(recorder)
      ..drawRect(ui.Rect.fromLTWH(0, 0, width / 1, height / 1), ui.Paint()..color = color)
      ..drawCircle(ui.Offset(width / 2, height / 3), width / 4, ui.Paint()..color = const ui.Color(0xFFFFFFFF));
    final image = await recorder.endRecording().toImage(width, height);
    return (await image.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List();
  });
  return bytes!;
}

/// Lets pictures load, which takes real time.
Future<void> loadPictures(WidgetTester tester) async {
  for (var i = 0; i < 3; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
    await tester.pumpAndSettle();
  }
}

/// Lets the app find [version] on GitHub, or the answer [status] without a version.
FakeInstaller publish(String? version, {int status = 404, String notes = '- Something new'}) {
  final installer = FakeInstaller();
  Updates.instance = Updates(installer, connect: () => MockClient((_) async => version == null
      ? http.Response('{}', status)
      : http.Response.bytes(
          utf8.encode(jsonEncode({
            'tag_name': 'v$version',
            'html_url': 'https://example.com/v$version',
            'body': notes,
            'assets': [
              {'name': 'JimBro-$version.apk', 'size': 61500000, 'browser_download_url': 'https://example.com/apk', 'digest': 'sha256:0'},
            ],
          })),
          200)));
  return installer;
}

/// Starts every test with an empty database, no real notifications, no other apps and no newer version.
FakeNotifications useEmptyApp() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  SharedPreferences.setMockInitialValues({});
  AppDatabase.instance = AppDatabase(NativeDatabase.memory());
  PhotoDatabase.instance = PhotoDatabase(NativeDatabase.memory());
  PhotoPicker.instance = FakePhotoPicker();
  final notifications = FakeNotifications();
  Reminders.instance = Reminders(notifications);
  HealthSync.instance = HealthSync(FakeHealthApps());
  publish(null);
  Files.instance = FakeFiles();
  BackupFolder.instance = FakeFolders();
  AutoBackup.instance = AutoBackup();
  AutoBackup.clock = DateTime.now;
  Sharing.instance = FakeSharing();
  BarcodeScanner.instance = FakeScanner();
  answerAboutFood();
  return notifications;
}

/// Loads the real fonts, so text takes up as much room as in the app.
Future<void> loadFonts() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  final families = jsonDecode(await rootBundle.loadString('FontManifest.json')) as List;
  for (final family in families.cast<Map<String, dynamic>>()) {
    final loader = FontLoader(family['family'] as String);
    for (final font in (family['fonts'] as List).cast<Map<String, dynamic>>()) {
      loader.addFont(rootBundle.load(font['asset'] as String));
    }
    await loader.load();
  }
}

Future<void> startApp(WidgetTester tester, {Size size = const Size(390, 844), double textScale = 1, bool isNew = false, MyApp? app}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  await tester.pumpWidget(ChangeNotifierProvider(create: (_) => ThemeProvider(), child: app ?? MyApp(isNew: isNew)));
  await tester.pumpAndSettle();
}

/// Lets nothing be saved, like a full device does, until it's turned off again.
Future<void> refuseToSave(bool refuse) => AppDatabase.instance.customStatement('PRAGMA query_only = ${refuse ? 'ON' : 'OFF'}');

/// Creates a file for a database that is deleted after the test.
File aDatabaseFile() {
  final folder = Directory.systemTemp.createTempSync('jimbro_test');
  addTearDown(() async {
    await AppDatabase.reopen(); // Windows doesn't delete open files
    AppDatabase.open = AppDatabase.new;
    folder.deleteSync(recursive: true);
  });
  return File('${folder.path}/jim_bro.sqlite');
}

/// Lets [file] be the database of the app. [setup] runs right before it's opened.
void useDatabase(File file, {List<String> setup = const []}) {
  AppDatabase.open = () => AppDatabase(NativeDatabase(file, setup: (db) => setup.forEach(db.execute)));
  AppDatabase.instance = AppDatabase.open();
}

/// Saves a picture of the app to build/screenshots when the tests run with
/// `--dart-define=SCREENSHOTS=true`.
Future<void> screenshot(WidgetTester tester, String name) async {
  if (!const bool.fromEnvironment('SCREENSHOTS')) return;
  final view = tester.binding.renderViews.single;
  await tester.runAsync(() async {
    final layer = view.debugLayer! as OffsetLayer;
    final image = await layer.toImage(Offset.zero & tester.view.physicalSize);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    File('build/screenshots/$name.png')
      ..parent.createSync(recursive: true)
      ..writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}
