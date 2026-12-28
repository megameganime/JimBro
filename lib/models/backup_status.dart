/// What is known about the backups of this device.
class BackupStatus {
  /// The last one of any kind, or null when there is none.
  final DateTime? savedAt;

  /// Stands for what the user had entered by then, see Backup.fingerprint.
  final String? content;

  /// Where a backup is saved every week, or null when the user didn't choose a folder.
  final ({String location, String name, String tag})? folder;

  final DateTime? folderSavedAt;
  final String? folderContent;

  /// Whether the last weekly backup didn't work.
  final bool failed;

  /// Whether the user wants to know when there was no backup for a while.
  final bool reminds;
  final DateTime? remindedAt;

  const BackupStatus({
    this.savedAt,
    this.content,
    this.folder,
    this.folderSavedAt,
    this.folderContent,
    this.failed = false,
    this.reminds = true,
    this.remindedAt,
  });

  static const week = Duration(days: 7), month = Duration(days: 30);

  /// Whether it's time to save one in the folder. After a failure, it's tried again right away.
  bool isDue(DateTime now) => folder != null && (failed || _isOlder(folderSavedAt, week, now));

  /// Whether to remind the user, if there is anything new. [firstDay] is the first one they logged
  /// something for.
  bool mayRemind(DateTime now, DateTime? firstDay) =>
      reminds &&
      folder == null &&
      firstDay != null &&
      _isOlder(savedAt ?? firstDay, month, now) &&
      _isOlder(remindedAt, month, now);

  // a time in the future means that the clock was wrong
  static bool _isOlder(DateTime? time, Duration age, DateTime now) =>
      time == null || now.difference(time) >= age || time.difference(now) > const Duration(days: 1);
}
