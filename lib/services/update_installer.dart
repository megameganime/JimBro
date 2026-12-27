import 'package:http/http.dart' as http;
import 'package:jim_bro/models/app_release.dart';
import 'package:jim_bro/services/update_installer_web.dart' if (dart.library.io) 'package:jim_bro/services/update_installer_io.dart';

/// Puts a new version on this device. Browsers and the other platforms do that in different ways.
abstract class UpdateInstaller {
  const UpdateInstaller();

  factory UpdateInstaller.forThisDevice() = DeviceInstaller;

  /// How the name of the file for this device ends. Null where an app can't install its own update.
  String? get fileSuffix;

  /// Downloads [file] and installs it. Tells how much was downloaded, from 0 to 1.
  Stream<double> install(ReleaseFile file, http.Client client);

  /// Loads the newest version of a website.
  Future<void> reload();

  /// Removes the download and the old version after an update.
  Future<void> cleanUp();
}
