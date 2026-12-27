import 'dart:ffi' show Abi;
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:jim_bro/models/app_release.dart';
import 'package:jim_bro/services/update_installer.dart';
import 'package:jim_bro/services/updates.dart';
import 'package:path_provider/path_provider.dart';

/// Downloads new versions. Android's own installer takes over from there, while on Windows and
/// Linux the app replaces its own files and starts again.
class DeviceInstaller extends UpdateInstaller {
  static const _channel = MethodChannel('jim_bro/updates');

  /// The running program. Tests replace another one.
  final File program;

  /// Starts the new version and ends this one.
  final Future<void> Function(File program) restart;

  DeviceInstaller({File? program, this.restart = _startAndExit}) : program = program ?? File(Platform.resolvedExecutable);

  @override
  String? get fileSuffix => switch (defaultTargetPlatform) {
        TargetPlatform.android => '.apk',
        TargetPlatform.windows => '-windows-x64.zip',
        TargetPlatform.linux when Abi.current() != Abi.linuxArm64 => '-linux-x64.tar.gz',
        _ => null,
      };

  /// The only folder that Android's installer may read.
  static Future<Directory> _downloads() async => Directory('${(await getTemporaryDirectory()).path}/jim_bro_updates');

  @override
  Stream<double> install(ReleaseFile file, http.Client client) async* {
    try {
      final target = File('${(await _downloads()).path}/${file.name.split(RegExp(r'[/\\]')).last}');
      if (!await _isComplete(file, target)) {
        // not yield*, which would go on after an error
        await for (final progress in _download(file, target, client)) {
          yield progress;
        }
      }
      if (defaultTargetPlatform == TargetPlatform.android) {
        await _channel.invokeMethod<void>('install', target.path);
      } else {
        await _replace(target);
      }
    } on UpdateException {
      rethrow;
    } on Exception catch (error) {
      debugPrint('Update not installed: $error');
      throw UpdateException(switch (error) {
        FileSystemException() => 'The new version couldn\'t be saved. Is there enough space?',
        PlatformException() => 'Android couldn\'t open the installer.',
        _ => 'The download was interrupted. Try again.',
      });
    }
  }

  /// Whether [target] was downloaded before, for example when the user pressed cancel in the installer.
  static Future<bool> _isComplete(ReleaseFile file, File target) async =>
      await target.exists() && '${await sha256.bind(target.openRead()).first}' == file.sha256;

  static Stream<double> _download(ReleaseFile file, File target, http.Client client) async* {
    if (await target.parent.exists()) await target.parent.delete(recursive: true);
    await target.parent.create(recursive: true);
    final response = await client.send(http.Request('GET', file.url)).timeout(const Duration(seconds: 30));
    if (response.statusCode != 200) throw const UpdateException('The download isn\'t available. Try again later.');

    var received = 0, percent = 0;
    final output = await target.open(mode: FileMode.write);
    try {
      await for (final part in response.stream.timeout(const Duration(seconds: 30))) {
        await output.writeFrom(part);
        received += part.length;
        final now = received * 100 ~/ file.bytes;
        if (now > percent && now <= 100) yield (percent = now) / 100;
      }
    } finally {
      await output.close();
    }
    if (!await _isComplete(file, target)) {
      await target.delete();
      throw const UpdateException('The download is incomplete. Try again.');
    }
  }

  /// Puts the unpacked files of [archive] in place of the ones of the running app. Files in use can
  /// be renamed, but not deleted, so the old ones stay in a folder until the next start.
  Future<void> _replace(File archive) async {
    final app = program.parent;
    final work = _workFolder, fresh = Directory('${work.path}/new'), old = Directory('${work.path}/old');
    try {
      if (await work.exists()) await work.delete(recursive: true);
      await fresh.create(recursive: true);
    } on FileSystemException {
      throw const UpdateException('JimBro isn\'t allowed to change the folder it is in.', needsWebsite: true);
    }

    // relative names, because tar on Windows has trouble with letters like é in a path
    await archive.copy('${work.path}/update');
    final tar = Platform.isWindows ? '${Platform.environment['SystemRoot']}\\System32\\tar.exe' : 'tar';
    final unpacked = await Process.run(tar, ['-xf', '../update'], workingDirectory: fresh.path);
    final source = await _bundleIn(fresh);
    if (unpacked.exitCode != 0 || source == null) {
      debugPrint('Not unpacked: ${unpacked.stderr}');
      throw const UpdateException('The download is damaged. Try again.');
    }

    final moved = <(String, String)>[];
    Future<void> move(String from, String to) async {
      await File(to).parent.create(recursive: true);
      await File(from).rename(to);
      moved.add((from, to));
    }

    try {
      for (final file in await source.list(recursive: true).where((entry) => entry is File).toList()) {
        final name = file.path.substring(source.path.length + 1);
        // the user may have given the program another name
        final target = name == _programName ? program.path : '${app.path}/$name';
        if (await File(target).exists()) await move(target, '${old.path}/$name');
        await move(file.path, target);
      }
    } on FileSystemException catch (error) {
      debugPrint('Not replaced: $error');
      for (final (from, to) in moved.reversed) {
        try {
          await File(to).rename(from);
        } on FileSystemException catch (error) {
          debugPrint('Not brought back: $error');
        }
      }
      throw const UpdateException('The files of JimBro couldn\'t be replaced.', needsWebsite: true);
    }
    try {
      await restart(program);
    } on ProcessException catch (error) {
      debugPrint('New version not started: $error');
      throw const UpdateException('The update is installed. Close JimBro and open it again.');
    }
  }

  static final _programName = Platform.isWindows ? 'jim_bro.exe' : 'jim_bro';

  Directory get _workFolder => Directory('${program.parent.path}/.update');

  /// The folder with the program, which can be inside another folder in the archive.
  static Future<Directory?> _bundleIn(Directory folder) async {
    for (final candidate in [folder, ...await folder.list().where((entry) => entry is Directory).cast<Directory>().toList()]) {
      if (await File('${candidate.path}/$_programName').exists()) return candidate;
    }
    return null;
  }

  static Future<void> _startAndExit(File program) async {
    await Process.start(program.path, const [], workingDirectory: program.parent.path, mode: ProcessStartMode.detached);
    exit(0);
  }

  @override
  Future<void> reload() async {}

  @override
  Future<void> cleanUp() async {
    try {
      final folders = [
        await _downloads(),
        if (Platform.isWindows || Platform.isLinux) _workFolder,
      ];
      for (final folder in folders) {
        if (await folder.exists()) await folder.delete(recursive: true);
      }
    } on Exception catch (error) {
      // the old version may still be closing; the next start tries it again
      debugPrint('Old version not removed: $error');
    }
  }
}
