import 'dart:convert';

import 'package:crypto/crypto.dart' show sha256;
import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:jim_bro/local_storage/database.dart';
import 'package:jim_bro/local_storage/photo_database.dart';

/// Why a file can't be restored, in words for the user.
class BackupException implements Exception {
  final String message;

  const BackupException(this.message);

  @override
  String toString() => message;
}

/// Everything the app knows, as one file that can be restored on every platform.
class Backup {
  static const _format = 'jimbro-backup';
  static const _formatVersion = 1;

  static const _damaged = BackupException('This file is damaged, so nothing was changed.');

  final Map<String, List<Map<String, Object?>>> _tables;

  /// Only when the user wanted them in the file.
  final List<PhotoCopy> photos;

  Backup._(this._tables, this.photos);

  /// The tables in a backup, the ones others refer to first. The copy from before the last
  /// restore stays out of it, and what only this device needs.
  @visibleForTesting
  static List<TableInfo<Table, Object?>> tablesOf(AppDatabase db) =>
      db.allTables.where((table) => table != db.previousData && table != db.backupState).toList();

  /// Writes everything in [db] as text, with [photos] if there are any.
  static Future<String> write(AppDatabase db, {List<PhotoCopy> photos = const []}) => db.transaction(() async => jsonEncode({
        'format': _format,
        'version': _formatVersion,
        'databaseVersion': db.schemaVersion,
        if (photos.isNotEmpty)
          'photos': [
            for (final photo in photos) {'day': photo.day, 'bytes': base64Encode(photo.bytes)},
          ],
        'tables': {
          for (final table in tablesOf(db))
            table.actualTableName: [
              // the values as they are stored, in the order they were added
              for (final row in await db.customSelect('SELECT * FROM "${table.actualTableName}" ORDER BY rowid').get()) row.data,
            ],
        },
      }));

  /// Stands for everything the user entered. What other apps counted, and what the app only remembers
  /// for itself, makes no difference.
  static Future<String> fingerprint(AppDatabase db) => db.transaction(() async {
        final others = {db.steps, db.healthActivities, db.foodProducts, db.deletedScaleDays, db.sharedRecords};
        final data = StringBuffer();
        for (final table in tablesOf(db).where((table) => !others.contains(table))) {
          data.write(table.actualTableName);
          for (final row in await db.customSelect('SELECT * FROM "${table.actualTableName}" ORDER BY rowid').get()) {
            data.write(jsonEncode({...row.data}..remove(db.settings.updateCheckDay.name)));
          }
        }
        return '${sha256.convert(utf8.encode('$data'))}';
      });

  /// Reads the [content] of a file. Throws a [BackupException] when it isn't a backup for [db].
  static Backup read(String content, AppDatabase db) {
    const notABackup = BackupException("This file isn't a JimBro backup.");
    final Object? json;
    try {
      json = jsonDecode(content);
    } on FormatException {
      throw notABackup;
    }
    if (json is! Map || json['format'] != _format) throw notABackup;
    final version = json['version'], databaseVersion = json['databaseVersion'], tables = json['tables'];
    if (version is! int || databaseVersion is! int || tables is! Map) throw _damaged;
    if (version > _formatVersion || databaseVersion > db.schemaVersion) {
      throw const BackupException('This backup is from a newer version of JimBro. Update the app first.');
    }
    final known = {for (final table in tablesOf(db)) table.actualTableName: table};
    final result = <String, List<Map<String, Object?>>>{};
    for (final MapEntry(key: name, value: rows) in tables.entries) {
      final table = known[name];
      if (table == null || rows is! List) throw _damaged;
      result[table.actualTableName] = [
        for (final row in rows)
          if (row is Map && row.isNotEmpty && row.keys.every(table.columnsByName.containsKey) && row.values.every(_isValue))
            row.cast<String, Object?>()
          else
            throw _damaged,
      ];
    }
    return Backup._(result, _readPhotos(json['photos']));
  }

  static List<PhotoCopy> _readPhotos(Object? photos) {
    if (photos == null) return const [];
    try {
      return [
        for (final photo in photos as List)
          if (photo case {'day': final String day, 'bytes': final String bytes} when _isDay(day))
            (day: day, bytes: base64Decode(bytes))
          else
            throw _damaged,
      ];
    } on BackupException {
      rethrow;
    } catch (error) {
      throw _damaged;
    }
  }

  static bool _isValue(Object? value) => value == null || value is num || value is String;

  int get workouts => _tables['workouts']?.length ?? 0;
  int get weights => _tables['weights']?.length ?? 0;

  /// The latest day something was logged for.
  DateTime? get lastDay {
    final days = [
      for (final rows in _tables.values)
        for (final row in rows)
          if (row['day'] case final String day) ?DateTime.tryParse(day),
    ]..sort();
    return days.lastOrNull;
  }

  /// Replaces everything in [db], and keeps a copy of it for [undo]. A file with values the app
  /// can't use changes nothing; [tryOut] throws when it finds some.
  Future<void> restore(AppDatabase db, {required DateTime now, required Future<void> Function() tryOut}) =>
      db.transaction(() async {
        final before = await write(db);
        await _replace(db);
        try {
          await tryOut();
        } catch (error) {
          throw _damaged;
        }
        await db.into(db.previousData).insert(PreviousDataCompanion.insert(savedAt: now, content: before));
      });

  /// When something was restored, or null when there is nothing to undo.
  static Future<DateTime?> undoableSince(AppDatabase db) async =>
      (await (db.selectOnly(db.previousData)..addColumns([db.previousData.savedAt])).getSingleOrNull())
          ?.read(db.previousData.savedAt);

  /// Brings back what was there before the last restore.
  static Future<void> undo(AppDatabase db) => db.transaction(() async {
        final previous = await db.select(db.previousData).getSingle();
        await read(previous.content, db)._replace(db);
      });

  Future<void> _replace(AppDatabase db) async {
    try {
      for (final table in [...tablesOf(db), db.previousData].reversed) {
        await db.delete(table).go();
      }
      for (final table in tablesOf(db)) {
        for (final row in _tables[table.actualTableName] ?? const <Map<String, Object?>>[]) {
          final columns = row.keys.map((column) => '"$column"').join(', ');
          await db.customInsert(
            'INSERT INTO "${table.actualTableName}" ($columns) VALUES (${List.filled(row.length, '?').join(', ')})',
            variables: [for (final value in row.values) Variable(value)],
          );
        }
        // reads all of it, so values the app can't use are noticed now
        await db.select(table).get();
      }
      if (_tables['settings']?.length != 1) throw _damaged;
      await db.dateMeasurements();
      for (final rows in _tables.values) {
        for (final row in rows) {
          for (final column in const ['day', 'birth_day']) {
            if (row[column] case final day? when day is! String || !_isDay(day)) throw _damaged;
          }
        }
      }
    } on BackupException {
      rethrow;
    } catch (error) {
      throw _damaged;
    }
  }

  static bool _isDay(String text) => RegExp(r'^\d{4}-\d\d-\d\d$').hasMatch(text) && DateTime.tryParse(text) != null;
}
