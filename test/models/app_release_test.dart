import 'package:flutter_test/flutter_test.dart';
import 'package:jim_bro/models/app_release.dart';

void main() {
  AppVersion version(String text) => AppVersion.tryParse(text)!;

  group('versions', () {
    test('are read from the app and from the names of releases', () {
      for (final text in ['1.10.2', 'v1.10.2', '1.10.2+7', ' v1.10.2-beta ']) {
        expect('${version(text)}', '1.10.2', reason: text);
      }
    });

    test('are nothing else', () {
      for (final text in ['', '1.2', 'latest', 'v1.2.x', '1.2.3.4', 'version 1.2.3', '1.2.-3']) {
        expect(AppVersion.tryParse(text), isNull, reason: text);
      }
    });

    test('are compared by number, not by letter', () {
      expect(version('1.10.0') > version('1.9.9'), isTrue);
      expect(version('2.0.0') > version('1.99.99'), isTrue);
      expect(version('1.0.10') > version('1.0.9'), isTrue);
      expect(version('1.0.0') > version('1.0.1'), isFalse);
      expect(version('1.0.0') > version('v1.0.0+5'), isFalse);
      expect(version('1.0.0'), version('v1.0.0+5'));
    });
  });

  group('a release', () {
    final json = {
      'tag_name': 'v1.2.0',
      'html_url': 'https://example.com/releases/v1.2.0',
      'body': '- One\r\n- Two\r\n',
      'assets': [
        {'name': 'JimBro-1.2.0.apk', 'size': 100, 'browser_download_url': 'https://example.com/a.apk', 'digest': 'sha256:abc'},
        {'name': 'JimBro-1.2.0-windows-x64.zip', 'size': 200, 'browser_download_url': 'https://example.com/w.zip', 'digest': null},
        {'name': 'broken'},
      ],
    };

    test('is read from what GitHub answers', () {
      final release = AppRelease.tryParse(json)!;
      expect('${release.version}', '1.2.0');
      expect(release.notes, '- One\n- Two');
      expect(release.page.path, '/releases/v1.2.0');
      final apk = release.fileFor('.apk')!;
      expect((apk.bytes, apk.sha256, '${apk.url}'), (100, 'abc', 'https://example.com/a.apk'));
      expect(release.fileFor('-windows-x64.zip'), isNull, reason: 'it can\'t be checked');
      expect(release.fileFor('-linux-x64.tar.gz'), isNull);
      expect(release.fileFor(null), isNull);
    });

    test('can have no text and no files', () {
      final release = AppRelease.tryParse({...json, 'body': null, 'assets': null})!;
      expect(release.notes, isEmpty);
      expect(release.files, isEmpty);
    });

    test('only what changed is shown', () {
      final release = AppRelease.tryParse({...json, 'body': 'Intro\r\n\r\n<!-->\r\n### Fixes\r\n- One\r\n\r\n<!-->\r\n\r\nOlder'})!;
      expect(release.notes, '### Fixes\n- One');
    });

    test('is nothing else', () {
      expect(AppRelease.tryParse({...json, 'tag_name': 'nightly'}), isNull);
      expect(AppRelease.tryParse({'message': 'Not Found'}), isNull);
      expect(AppRelease.tryParse('text'), isNull);
    });
  });
}
