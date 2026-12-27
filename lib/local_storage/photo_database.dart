import 'package:drift/drift.dart';
import 'package:jim_bro/local_storage/database.dart';

part 'photo_database.g.dart';

@DataClassName('PhotoRow')
class Photos extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get day => text()();
  BlobColumn get bytes => blob()();
  // whether it came from the backup that was restored last
  BoolColumn get restored => boolean().withDefault(const Constant(false))();
}

/// A progress photo, without the picture itself.
typedef BodyPhoto = ({int id, DateTime day});

/// A photo in a backup.
typedef PhotoCopy = ({String day, Uint8List bytes});

/// Progress photos. They are in a file of their own, which Android leaves out of its backups in the
/// cloud, see android/app/src/main/res/xml.
@DriftDatabase(tables: [Photos])
class PhotoDatabase extends _$PhotoDatabase {
  PhotoDatabase([QueryExecutor? executor]) : super(executor ?? openAppDatabase('jim_bro_photos'));

  static PhotoDatabase? _instance;

  static PhotoDatabase get instance => _instance ??= PhotoDatabase();

  static set instance(PhotoDatabase database) => _instance = database;

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        // overwrites what is deleted
        beforeOpen: (details) => customStatement('PRAGMA secure_delete = ON'),
      );

  static String _keyOf(DateTime day) =>
      '${'${day.year}'.padLeft(4, '0')}-${'${day.month}'.padLeft(2, '0')}-${'${day.day}'.padLeft(2, '0')}';

  /// All photos, oldest first.
  Future<List<BodyPhoto>> list() async {
    final query = selectOnly(photos)
      ..addColumns([photos.id, photos.day])
      ..orderBy([OrderingTerm.asc(photos.day), OrderingTerm.asc(photos.id)]);
    return [
      for (final row in await query.get()) (id: row.read(photos.id)!, day: DateTime.parse(row.read(photos.day)!)),
    ];
  }

  Future<Uint8List> read(int id) async => (await (select(photos)..where((p) => p.id.equals(id))).getSingle()).bytes;

  /// Adds a photo, or brings back a deleted one with its [id].
  Future<void> add(DateTime day, Uint8List bytes, {int? id}) =>
      into(photos).insert(PhotosCompanion.insert(id: Value.absentIfNull(id), day: _keyOf(day), bytes: bytes));

  Future<void> move(int id, DateTime day) =>
      (update(photos)..where((p) => p.id.equals(id))).write(PhotosCompanion(day: Value(_keyOf(day))));

  Future<void> remove(int id) => (delete(photos)..where((p) => p.id.equals(id))).go();

  Future<void> clear() => delete(photos).go();

  Future<List<PhotoCopy>> copy() async =>
      [for (final row in await select(photos).get()) (day: row.day, bytes: row.bytes)];

  /// Adds the photos of a backup that aren't there yet.
  Future<void> restore(List<PhotoCopy> copies) => transaction(() async {
        await update(photos).write(const PhotosCompanion(restored: Value(false)));
        for (final copy in copies) {
          final same = await (selectOnly(photos)
                ..addColumns([photos.id])
                ..where(photos.day.equals(copy.day) & photos.bytes.equals(copy.bytes)))
              .get();
          if (same.isNotEmpty) continue;
          await into(photos).insert(PhotosCompanion.insert(day: copy.day, bytes: copy.bytes, restored: const Value(true)));
        }
      });

  Future<void> undoRestore() => (delete(photos)..where((p) => p.restored.equals(true))).go();
}
