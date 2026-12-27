/// A version of the app, like 1.10.2. What follows it, like a build number, doesn't count.
class AppVersion implements Comparable<AppVersion> {
  final int major;
  final int minor;
  final int patch;

  const AppVersion(this.major, this.minor, this.patch);

  /// Also reads the names of releases, like v1.10.2. Null when [text] is something else.
  static AppVersion? tryParse(String text) {
    final match = RegExp(r'^v?(\d{1,9})\.(\d{1,9})\.(\d{1,9})(?:[+-].*)?$').firstMatch(text.trim());
    return match == null ? null : AppVersion(int.parse(match[1]!), int.parse(match[2]!), int.parse(match[3]!));
  }

  @override
  int compareTo(AppVersion other) {
    if (major != other.major) return major.compareTo(other.major);
    if (minor != other.minor) return minor.compareTo(other.minor);
    return patch.compareTo(other.patch);
  }

  bool operator >(AppVersion other) => compareTo(other) > 0;

  @override
  bool operator ==(Object other) => other is AppVersion && compareTo(other) == 0;

  @override
  int get hashCode => Object.hash(major, minor, patch);

  @override
  String toString() => '$major.$minor.$patch';
}

/// A file of a release, for one platform.
class ReleaseFile {
  final String name;
  final int bytes;
  final Uri url;

  /// The SHA-256 that GitHub calculated when the file was uploaded.
  final String sha256;

  const ReleaseFile({required this.name, required this.bytes, required this.url, required this.sha256});

  /// Null when something is missing. A file that can't be checked is never installed.
  static ReleaseFile? tryParse(Object? json) => switch (json) {
        {
          'name': final String name,
          'size': final int bytes && > 0,
          'browser_download_url': final String url,
          'digest': final String digest,
        }
            when digest.startsWith('sha256:') =>
          ReleaseFile(name: name, bytes: bytes, url: Uri.parse(url), sha256: digest.substring('sha256:'.length)),
        _ => null,
      };
}

/// A version of the app that was published on GitHub.
class AppRelease {
  final AppVersion version;

  /// What changed, without the rest of the text on the release page.
  final String notes;

  /// Where people can read about it and download it.
  final Uri page;
  final List<ReleaseFile> files;

  const AppRelease({required this.version, required this.notes, required this.page, this.files = const []});

  /// Reads GitHub's answer. Null when it isn't a release with a version.
  static AppRelease? tryParse(Object? json) {
    if (json case {'tag_name': final String tag, 'html_url': final String page}) {
      final version = AppVersion.tryParse(tag);
      if (version == null) return null;
      return AppRelease(
        version: version,
        notes: _changesIn((json['body'] as String? ?? '').replaceAll('\r\n', '\n')),
        page: Uri.parse(page),
        files: [
          for (final file in json['assets'] as List? ?? const [])
            ?ReleaseFile.tryParse(file),
        ],
      );
    }
    return null;
  }

  /// The part between the first two "<!-->", which tool/release_notes.sh adds and GitHub hides.
  static String _changesIn(String body) {
    final parts = body.split('<!-->');
    return (parts.length > 1 ? parts[1] : body).trim();
  }

  /// The file whose name ends with [suffix].
  ReleaseFile? fileFor(String? suffix) =>
      suffix == null ? null : files.where((file) => file.name.toLowerCase().endsWith(suffix)).firstOrNull;
}
