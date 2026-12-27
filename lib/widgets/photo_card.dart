import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:jim_bro/local_storage/photo_database.dart';
import 'package:jim_bro/logic/formats.dart';
import 'package:jim_bro/pages/photos_page.dart';
import 'package:jim_bro/services/photo_picker.dart';
import 'package:jim_bro/theme/theme.dart';
import 'package:jim_bro/widgets/glass.dart';
import 'package:jim_bro/widgets/menu.dart';

/// The user's progress photos, which only exist inside the app.
class PhotoCard extends StatefulWidget {
  const PhotoCard({super.key});

  @override
  State<PhotoCard> createState() => _PhotoCardState();
}

class _PhotoCardState extends State<PhotoCard> {
  List<BodyPhoto> _photos = const [];

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    final lost = await PhotoPicker.instance.findLost();
    if (lost != null) await _add(lost);
    await _load();
  }

  Future<void> _load() async {
    final photos = await PhotoDatabase.instance.list();
    if (mounted) setState(() => _photos = photos);
  }

  /// Returns whether [bytes] are a picture the app can show.
  Future<bool> _add(Uint8List bytes) async {
    try {
      (await ui.instantiateImageCodec(bytes, targetWidth: 32)).dispose();
    } catch (error) {
      return false;
    }
    await PhotoDatabase.instance.add(DateTime.now(), bytes);
    return true;
  }

  Future<void> _pick({required bool camera}) async {
    final messenger = ScaffoldMessenger.of(context);
    String? problem;
    try {
      final bytes = await PhotoPicker.instance.pick(camera: camera);
      if (bytes == null) return;
      if (!await _add(bytes)) problem = 'The app can’t show this file. Try a JPEG or PNG.';
    } catch (error) {
      debugPrint('No photo: $error');
      problem = camera ? 'The camera couldn’t be opened. Is the app allowed to use it?' : 'The photo couldn’t be opened.';
    }
    if (problem == null) return _load();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(problem)));
  }

  Future<void> _choose(BuildContext button) async {
    if (!PhotoPicker.instance.hasCamera) return _pick(camera: false);
    final camera = await openMenu(button, const [
      PopupMenuItem(value: true, child: Text('Take photo')),
      PopupMenuItem(value: false, child: Text('Choose photo')),
    ]);
    if (camera != null) await _pick(camera: camera);
  }

  Future<void> _open(BodyPhoto photo) async {
    await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => PhotosPage(photos: _photos, first: photo)));
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(child: SectionTitle('Photos')),
              Builder(
                builder: (context) =>
                    IconButton(tooltip: 'Add photo', icon: const Icon(Icons.add_a_photo_outlined), onPressed: () => _choose(context)),
              ),
            ],
          ),
          if (_photos.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final photo in _photos.reversed)
                  InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => _open(photo),
                    child: Column(
                      children: [
                        SizedBox(width: 84, height: 112, child: StoredPhoto(photo, fit: BoxFit.cover, cacheWidth: 252)),
                        const SizedBox(height: 4),
                        Text(Formats.date(photo.day), style: TextStyle(fontSize: 12, color: context.palette.ink2)),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Reads a photo from the app and shows it.
class StoredPhoto extends StatefulWidget {
  final BodyPhoto photo;
  final BoxFit fit;
  final int? cacheWidth;

  StoredPhoto(this.photo, {required this.fit, this.cacheWidth}) : super(key: ValueKey(photo.id));

  @override
  State<StoredPhoto> createState() => _StoredPhotoState();
}

class _StoredPhotoState extends State<StoredPhoto> {
  late final Future<Uint8List> _bytes = PhotoDatabase.instance.read(widget.photo.id);

  @override
  Widget build(BuildContext context) => FutureBuilder(
        future: _bytes,
        builder: (context, snapshot) => switch (snapshot.data) {
          null => const SizedBox.expand(),
          final bytes => ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.memory(
                bytes,
                fit: widget.fit,
                cacheWidth: widget.cacheWidth,
                gaplessPlayback: true,
                semanticLabel: 'Photo from ${Formats.date(widget.photo.day)}',
                errorBuilder: (_, _, _) => Icon(Icons.broken_image_outlined, color: context.palette.muted),
              ),
            ),
        },
      );
}
