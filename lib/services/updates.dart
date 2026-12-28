import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/models/app_release.dart';
import 'package:jim_bro/services/update_installer.dart';
import 'package:jim_bro/version.dart';
import 'package:url_launcher/url_launcher.dart';

/// Tells the user why an update didn't work.
class UpdateException implements Exception {
  final String message;

  /// Whether the user has to get the new version from the website instead.
  final bool needsWebsite;

  const UpdateException(this.message, {this.needsWebsite = false});

  @override
  String toString() => message;
}

/// How a new version gets on this device.
enum UpdateWay {
  /// The app downloads and installs it.
  install,

  /// The browser has to load the page again.
  reload,

  /// The user has to get it from the website.
  website,
}

/// Finds newer versions of the app and installs them.
class Updates {
  /// The updates used by the whole app.
  static Updates instance = Updates(UpdateInstaller.forThisDevice());

  static const _releases = String.fromEnvironment(
    'UPDATES', // for trying an update before it is published
    defaultValue: 'https://api.github.com/repos/megameganime/JimBro/releases/latest',
  );

  final UpdateInstaller _installer;
  final http.Client Function() _connect;

  Updates(this._installer, {http.Client Function() connect = http.Client.new}) : _connect = connect;

  /// The version that is running.
  AppVersion get installed => AppVersion.tryParse(appVersion)!;

  UpdateWay wayOf(AppRelease release) => kIsWeb
      ? UpdateWay.reload
      : fileOf(release) == null
          ? UpdateWay.website
          : UpdateWay.install;

  /// The file of [release] for this device.
  ReleaseFile? fileOf(AppRelease release) => release.fileFor(_installer.fileSuffix);

  /// The newest version, or null when it is already running. Throws an [UpdateException].
  Future<AppRelease?> check() async {
    final newest = kIsWeb ? await _onWebsite() : await _onGitHub();
    return newest != null && newest.version > installed ? newest : null;
  }

  DateTime? _lastTry;

  /// A newer version that can be installed on this device, or null. Looks for one at most once a
  /// day. When that doesn't work, it says nothing and tries again after an hour at the earliest.
  Future<AppRelease?> checkDaily() async {
    final now = DateTime.now();
    if (_lastTry case final last? when now.difference(last).abs() < const Duration(hours: 1)) return null;
    try {
      if (await StorageService.wasUpdateChecked()) return null;
      _lastTry = now;
      final release = await check();
      await StorageService.saveUpdateCheck();
      return release == null || wayOf(release) == UpdateWay.website ? null : release;
    } catch (error) {
      debugPrint('Not checked for updates: $error');
      return null;
    }
  }

  Future<AppRelease?> _onGitHub() async {
    final response = await _get(Uri.parse(_releases));
    return switch (response.statusCode) {
      200 => AppRelease.tryParse(_decode(response)),
      404 => null, // nothing was published yet
      403 || 429 => throw const UpdateException('That was checked too often. Try again in an hour.'),
      _ => throw _unreadable,
    };
  }

  /// A website always has its newest version. The browser may only have loaded an older one.
  Future<AppRelease?> _onWebsite() async {
    final page = Uri.base.removeFragment();
    final response = await _get(page.resolve('version.json').replace(queryParameters: {'t': '${DateTime.now().millisecondsSinceEpoch}'}));
    if (response.statusCode != 200) throw _unreadable;
    if (_decode(response) case {'version': final String text}) {
      if (AppVersion.tryParse(text) case final version?) return AppRelease(version: version, notes: '', page: page);
    }
    throw _unreadable;
  }

  static const _unreadable = UpdateException('The website has a problem. Try again later.');

  static Object? _decode(http.Response response) {
    try {
      return jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      throw _unreadable;
    }
  }

  Future<http.Response> _get(Uri url) async {
    final client = _connect();
    try {
      return await client.get(url).timeout(const Duration(seconds: 20));
    } on Exception catch (error) {
      debugPrint('No answer from $url: $error');
      throw const UpdateException('No connection. Are you online?');
    } finally {
      client.close();
    }
  }

  /// Installs [release] and tells how much of it was downloaded, from 0 to 1. After that, the app
  /// closes or the system takes over. Stop listening to cancel. The errors are [UpdateException]s.
  Stream<double> install(AppRelease release) async* {
    switch (wayOf(release)) {
      case UpdateWay.install:
        final client = _connect();
        try {
          yield* _installer.install(fileOf(release)!, client);
        } finally {
          client.close();
        }
      case UpdateWay.reload:
        await _installer.reload();
      case UpdateWay.website:
        await openWebsite(release);
    }
  }

  Future<void> openWebsite(AppRelease release) => launchUrl(release.page, mode: LaunchMode.externalApplication);

  /// Removes what an update left behind. Call this when the app starts.
  Future<void> cleanUp() => _installer.cleanUp();
}
