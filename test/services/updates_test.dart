import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:jim_bro/local_storage/database.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/models/app_release.dart';
import 'package:jim_bro/services/update_installer_io.dart';
import 'package:jim_bro/services/updates.dart';
import 'package:jim_bro/version.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  late Directory folder;
  late File program;
  late List<File> restarted;
  final installed = <String>[];

  setUp(() async {
    folder = await Directory.systemTemp.createTemp('jim bro é ');
    program = File('${folder.path}/app/${Platform.isWindows ? 'jim_bro.exe' : 'jim_bro'}');
    restarted = [];
    installed.clear();
    messenger.setMockMethodCallHandler(const MethodChannel('plugins.flutter.io/path_provider'), (_) async => folder.path);
    messenger.setMockMethodCallHandler(const MethodChannel('jim_bro/updates'), (call) async => installed.add(call.arguments as String));
  });

  tearDown(() async {
    debugDefaultTargetPlatformOverride = null;
    await folder.delete(recursive: true);
  });

  Updates updates(Future<http.Response> Function(http.Request) answer) => Updates(
        DeviceInstaller(program: program, restart: (program) async => restarted.add(program)),
        connect: () => MockClient(answer),
      );

  Map<String, Object?> release(String version, [List<Map<String, Object?>> files = const []]) => {
        'tag_name': 'v$version',
        'html_url': 'https://example.com/releases/v$version',
        'body': '- New things',
        'assets': files,
      };

  test('the version is the same as in pubspec.yaml', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(RegExp(r'^version: (.*)\+\d+\s*$', multiLine: true).firstMatch(pubspec)![1], appVersion);
  });

  test('looking by itself takes one request a day, and one an hour without an answer', () async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    SharedPreferences.setMockInitialValues({});
    AppDatabase.instance = AppDatabase(NativeDatabase.memory());
    addTearDown(() => AppDatabase.instance.close());
    var requests = 0, status = 500;
    Updates start() => updates((_) async {
          requests++;
          return http.Response(jsonEncode(release('0.0.1')), status);
        });
    var app = start();
    for (var i = 0; i < 3; i++) {
      expect(await app.checkDaily(), isNull);
    }
    expect(requests, 1);
    status = 200;
    for (var i = 0; i < 3; i++) {
      app = start();
      expect(await app.checkDaily(), isNull);
    }
    expect(requests, 2);
    await StorageService.saveUpdateCheck(DateTime.now().subtract(const Duration(days: 1)));
    await start().checkDaily();
    expect(requests, 3);
  });

  group('checking', () {
    Future<AppRelease?> check(int status, [Object? body]) =>
        updates((_) async => http.Response(jsonEncode(body), status)).check();

    test('finds only newer versions', () async {
      final newer = await check(200, release('999.0.0'));
      expect('${newer!.version}', '999.0.0');
      expect(newer.notes, '- New things');
      expect(await check(200, release(appVersion)), isNull);
      expect(await check(200, release('0.0.1')), isNull);
    });

    test('works before anything was published', () async => expect(await check(404, {'message': 'Not Found'}), isNull));

    test('explains what went wrong', () async {
      Matcher says(String text) => throwsA(isA<UpdateException>().having((error) => error.message, 'message', contains(text)));
      await expectLater(check(403), says('too often'));
      await expectLater(check(500), says('website has a problem'));
      await expectLater(updates((_) async => throw const SocketException('offline')).check(), says('online'));
      await expectLater(updates((_) async => throw http.ClientException('broken')).check(), says('online'));
      await expectLater(updates((_) async => http.Response('<html>', 200)).check(), says('website has a problem'));
    });
  });

  group('installing', () {
    AppRelease releaseWith(String suffix, List<int> bytes, {String? digest}) => AppRelease.tryParse(release('999.0.0', [
          {
            'name': 'JimBro-999.0.0$suffix',
            'size': bytes.length,
            'browser_download_url': 'https://example.com/file',
            'digest': 'sha256:${digest ?? sha256.convert(bytes)}',
          },
        ]))!;

    Matcher fails(String text) =>
        emitsInOrder([emitsThrough(emitsError(isA<UpdateException>().having((error) => error.message, 'message', contains(text)))), emitsDone]);

    test('on Android hands the download to the installer, and uses it again after a cancel', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      final bytes = List.generate(100000, (i) => i % 251), newer = releaseWith('.apk', bytes);
      var downloads = 0;
      final service = updates((_) async {
        downloads++;
        return http.Response.bytes(bytes, 200);
      });
      expect(service.wayOf(newer), UpdateWay.install);
      expect((await service.install(newer).toList()).last, 1);
      expect(await File(installed.single).readAsBytes(), bytes);
      expect(installed.single, contains('jim_bro_updates'));

      await service.install(newer).toList();
      expect((installed.length, downloads), (2, 1));

      await service.cleanUp();
      expect(await File(installed.first).exists(), isFalse);
    });

    test('refuses a download that is incomplete or was changed', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      final bytes = utf8.encode('the new version');
      final service = updates((_) async => http.Response.bytes(bytes, 200));
      await expectLater(service.install(releaseWith('.apk', bytes, digest: 'abc')), fails('incomplete'));
      await expectLater(updates((_) async => http.Response('', 404)).install(releaseWith('.apk', bytes)), fails('isn\'t available'));
      expect(installed, isEmpty);
    });

    test('is not offered where an app can\'t do it', () {
      final newer = releaseWith('.apk', [1]);
      for (final platform in [TargetPlatform.iOS, TargetPlatform.windows, TargetPlatform.linux]) {
        debugDefaultTargetPlatformOverride = platform;
        expect(updates((_) async => http.Response('', 200)).wayOf(newer), UpdateWay.website, reason: '$platform');
      }
    });

    group('on a computer', () {
      final name = Platform.isWindows ? 'jim_bro.exe' : 'jim_bro';
      final suffix = Platform.isWindows ? '-windows-x64.zip' : '-linux-x64.tar.gz';

      File inApp(String name) => File('${program.parent.path}/$name');

      Future<void> write(File file, String text) async {
        await file.parent.create(recursive: true);
        await file.writeAsString(text);
      }

      /// Packs [files] like a release, in a folder of their own.
      Future<List<int>> pack(Map<String, String> files) async {
        for (final MapEntry(key: name, value: text) in files.entries) {
          await write(File('${folder.path}/pack/JimBro/$name'), text);
        }
        final tar = Platform.isWindows ? '${Platform.environment['SystemRoot']}\\System32\\tar.exe' : 'tar';
        final packed = await Process.run(tar, [Platform.isWindows ? '-acf' : '-czf', '../packed$suffix', 'JimBro'],
            workingDirectory: '${folder.path}/pack');
        expect(packed.exitCode, 0, reason: '${packed.stderr}');
        return File('${folder.path}/packed$suffix').readAsBytes();
      }

      setUp(() async {
        debugDefaultTargetPlatformOverride = Platform.isWindows ? TargetPlatform.windows : TargetPlatform.linux;
        await write(program, 'old program');
        await write(inApp('data/app.so'), 'old code');
        await write(inApp('my notes.txt'), 'not part of the app');
      });

      test('replaces the files of the app and starts it again', () async {
        final bytes = await pack({name: 'new program', 'data/app.so': 'new code', 'data/more/new.txt': 'new file'});
        final service = updates((_) async => http.Response.bytes(bytes, 200));
        await service.install(releaseWith(suffix, bytes)).drain<void>();
        expect(restarted.single.path, program.path);
        expect(await program.readAsString(), 'new program');
        expect(await inApp('data/app.so').readAsString(), 'new code');
        expect(await inApp('data/more/new.txt').readAsString(), 'new file');
        expect(await inApp('my notes.txt').readAsString(), 'not part of the app');

        await service.cleanUp();
        final left = await program.parent.list().map((entry) => entry.uri.pathSegments.lastWhere((part) => part.isNotEmpty)).toSet();
        expect(left, {name, 'data', 'my notes.txt'});
      });

      test('keeps the name the user gave the program', () async {
        program = await program.rename('${program.parent.path}/My JimBro${Platform.isWindows ? '.exe' : ''}');
        final bytes = await pack({name: 'new program'});
        await updates((_) async => http.Response.bytes(bytes, 200)).install(releaseWith(suffix, bytes)).drain<void>();
        expect(await program.readAsString(), 'new program');
        expect(await inApp(name).exists(), isFalse);
      });

      test('brings the old version back when a file can\'t be replaced', () async {
        // a folder is where a file of the new version has to go
        await inApp('stuck.dll/inside').create(recursive: true);
        final bytes = await pack({name: 'new program', 'data/app.so': 'new code', 'stuck.dll': 'new file', 'z.dll': 'new file'});
        await expectLater(updates((_) async => http.Response.bytes(bytes, 200)).install(releaseWith(suffix, bytes)), fails('couldn\'t be replaced'));
        expect(restarted, isEmpty);
        expect(await program.readAsString(), 'old program');
        expect(await inApp('data/app.so').readAsString(), 'old code');
        expect(await inApp('z.dll').exists(), isFalse);
      });

      test('refuses a file that isn\'t JimBro', () async {
        for (final bytes in [utf8.encode('no archive'), await pack({'other.txt': 'something else'})]) {
          await expectLater(updates((_) async => http.Response.bytes(bytes, 200)).install(releaseWith(suffix, bytes)), fails('damaged'));
        }
        expect(await program.readAsString(), 'old program');
      });
    });
  });
}
