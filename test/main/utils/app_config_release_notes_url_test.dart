import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tmail_ui_user/main/utils/app_config.dart';

void main() {
  group('AppConfig.releaseNotesUrl', () {
    const cases = <String, String?>{
      'https://example.com/releases': 'https://example.com/releases',
      'http://example.com/releases': 'http://example.com/releases',
      '  https://example.com/releases  ': 'https://example.com/releases',
      '': null,
      '/releases': null,
      'example.com/releases': null,
      'https://': null,
      'ftp://example.com/releases': null,
      'javascript:alert(1)': null,
    };

    for (final entry in cases.entries) {
      test('should resolve "${entry.key}" to ${entry.value}', () {
        dotenv.testLoad(mergeWith: {'RELEASE_NOTES_URL': entry.key});

        expect(AppConfig.releaseNotesUrl, entry.value);
      });
    }

    test('should be null when RELEASE_NOTES_URL is missing', () {
      dotenv.testLoad(mergeWith: {});

      expect(AppConfig.releaseNotesUrl, isNull);
    });
  });
}
