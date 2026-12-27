import 'package:flutter/material.dart';
import 'package:jim_bro/local_storage/photo_database.dart';
import 'package:jim_bro/logic/formats.dart';
import 'package:jim_bro/widgets/glass.dart';
import 'package:jim_bro/widgets/photo_card.dart';

/// Shows two photos side by side, to see what changed in between.
class PhotosPage extends StatefulWidget {
  /// Oldest first, never empty.
  final List<BodyPhoto> photos;

  /// The one that was tapped. The latest is next to it, or the oldest.
  final BodyPhoto first;

  const PhotosPage({super.key, required this.photos, required this.first});

  @override
  State<PhotosPage> createState() => _PhotosPageState();
}

class _PhotosPageState extends State<PhotosPage> {
  late List<BodyPhoto> _photos = widget.photos;
  late final List<int> _shown = [
    for (final photo in widget.first == _photos.last ? [_photos.first, _photos.last] : [widget.first, _photos.last]) photo.id,
  ];

  Future<void> _load() async {
    final photos = await PhotoDatabase.instance.list();
    if (!mounted) return;
    if (photos.isEmpty) return Navigator.of(context).pop();
    setState(() {
      _photos = photos;
      for (final (side, id) in _shown.indexed) {
        if (photos.every((photo) => photo.id != id)) _shown[side] = (side == 0 ? photos.first : photos.last).id;
      }
    });
  }

  Future<void> _delete(BodyPhoto photo) async {
    final database = PhotoDatabase.instance, bytes = await database.read(photo.id);
    await database.remove(photo.id);
    if (_photos.length > 1 && mounted) {
      offerUndo(context, 'the photo from ${Formats.date(photo.day)}', () async {
        await database.add(photo.day, bytes, id: photo.id);
        await _load();
      });
    }
    await _load();
  }

  Future<void> _confirmDelete(BodyPhoto photo) async {
    // the page closes with the last one, so it can't be brought back
    if (_photos.length > 1) return _delete(photo);
    final sure = await showGlassDialog<bool>(
      context: context,
      builder: (ctx) => GlassDialog(
        title: const Text('Delete photo?'),
        content: const Text('You can’t undo this.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Delete')),
        ],
      ),
    );
    if (sure ?? false) await _delete(photo);
  }

  Future<void> _move(BodyPhoto photo) async {
    final day = await showDatePicker(context: context, initialDate: photo.day, firstDate: DateTime(2000), lastDate: DateTime.now());
    if (day == null) return;
    await PhotoDatabase.instance.move(photo.id, day);
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      appBar: glassAppBar(context, title: const Text('Photos')),
      body: Builder(
        builder: (context) => Padding(
          padding: glassPagePadding(context),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final side in _photos.length == 1 ? const [0] : const [0, 1]) ...[
                if (side == 1) const SizedBox(width: 12),
                Expanded(child: _buildSide(side)),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSide(int side) {
    final index = _photos.indexWhere((photo) => photo.id == _shown[side]), photo = _photos[index];
    VoidCallback? show(int index) =>
        index < 0 || index >= _photos.length ? null : () => setState(() => _shown[side] = _photos[index].id);
    return GlassCard(
      padding: const EdgeInsets.all(8),
      child: Column(
        children: [
          TextButton(
            onPressed: () => _move(photo),
            // smaller instead of broken in the middle of the year
            child: FittedBox(fit: BoxFit.scaleDown, child: Text(Formats.date(photo.day))),
          ),
          Wrap(
            alignment: WrapAlignment.center,
            children: [
              if (_photos.length > 1) ...[
                IconButton(tooltip: 'Photo before', icon: const Icon(Icons.chevron_left), onPressed: show(index - 1)),
                IconButton(tooltip: 'Photo after', icon: const Icon(Icons.chevron_right), onPressed: show(index + 1)),
              ],
              IconButton(
                tooltip: 'Delete photo from ${Formats.date(photo.day)}',
                icon: const Icon(Icons.delete_outline),
                onPressed: () => _confirmDelete(photo),
              ),
            ],
          ),
          // below the buttons, where messages cover only a part of it
          Expanded(child: StoredPhoto(photo, fit: BoxFit.contain)),
        ],
      ),
    );
  }
}
