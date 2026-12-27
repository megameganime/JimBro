import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:jim_bro/services/files.dart';
import 'package:share_plus/share_plus.dart';

/// Passes texts and pictures on to other apps. Computers and browsers have no good way for that, so
/// there a text is copied and a picture is saved.
class Sharing {
  static Sharing instance = Sharing();

  bool get opensApps => !kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS);

  /// Large iPads show the choice of apps next to [origin].
  Future<void> text(String text, {Rect? origin}) => opensApps
      ? SharePlus.instance.share(ShareParams(text: text, sharePositionOrigin: origin))
      : Clipboard.setData(ClipboardData(text: text));

  /// Returns false if the user cancels.
  Future<bool> picture(String name, Uint8List png, {Rect? origin}) async {
    if (!opensApps) return Files.instance.save(name, png, mimeType: 'image/png');
    final result = await SharePlus.instance.share(ShareParams(
      files: [XFile.fromData(png, mimeType: 'image/png', name: name)],
      fileNameOverrides: [name],
      sharePositionOrigin: origin,
    ));
    return result.status != ShareResultStatus.dismissed;
  }
}
