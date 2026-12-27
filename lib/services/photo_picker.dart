import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:jim_bro/services/temporary_files_web.dart' if (dart.library.io) 'package:jim_bro/services/temporary_files_io.dart';

/// Takes photos or lets the user choose one, on every platform.
class PhotoPicker {
  static PhotoPicker instance = PhotoPicker();

  final _picker = ImagePicker();

  bool get hasCamera => _picker.supportsImageSource(ImageSource.camera);

  /// Returns null if the user cancels.
  Future<Uint8List?> pick({required bool camera}) async => _read(await _picker.pickImage(
        source: camera ? ImageSource.camera : ImageSource.gallery,
        // enough for a whole screen
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 85,
        requestFullMetadata: false,
      ));

  /// The photo that was taken while Android closed the app to save memory.
  Future<Uint8List?> findLost() async => kIsWeb || defaultTargetPlatform != TargetPlatform.android
      ? null
      : _read((await _picker.retrieveLostData()).file);

  Future<Uint8List?> _read(XFile? file) async {
    if (file == null) return null;
    final bytes = await file.readAsBytes();
    // phones give the app a copy of its own, computers the user's file
    final isCopy = const {TargetPlatform.android, TargetPlatform.iOS}.contains(defaultTargetPlatform);
    if (isCopy && !kIsWeb) await deleteTemporaryFile(file.path);
    return bytes;
  }
}
