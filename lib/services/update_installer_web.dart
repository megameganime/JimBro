import 'dart:js_interop';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:jim_bro/models/app_release.dart';
import 'package:jim_bro/services/update_installer.dart';
import 'package:web/web.dart' as web;

/// A browser gets a new version by loading the page again.
class DeviceInstaller extends UpdateInstaller {
  const DeviceInstaller();

  @override
  String? get fileSuffix => null;

  @override
  Stream<double> install(ReleaseFile file, http.Client client) => const Stream.empty();

  /// Browsers may keep using files they already have, so everything this page loaded is fetched
  /// again before the page is.
  @override
  Future<void> reload() async {
    final origin = web.window.location.origin;
    final files = {
      web.document.baseURI,
      for (final file in web.window.performance.getEntriesByType('resource').toDart)
        if (file.name.startsWith('$origin/')) file.name,
    };
    try {
      await Future.wait([for (final file in files) web.window.fetch(file.toJS, web.RequestInit(cache: 'reload')).toDart])
          .timeout(const Duration(seconds: 30));
    } catch (error) {
      debugPrint('Not everything was fetched again: $error');
    }
    web.window.location.reload();
  }

  @override
  Future<void> cleanUp() async {}
}
