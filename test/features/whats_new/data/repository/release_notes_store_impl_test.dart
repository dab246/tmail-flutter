import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tmail_ui_user/features/whats_new/data/repository/release_notes_store_impl.dart';

class _FakeAssetBundle extends CachingAssetBundle {
  final Map<String, String> files;

  _FakeAssetBundle(this.files);

  @override
  Future<ByteData> load(String key) async {
    final file = files[key];
    if (file == null) throw FlutterError('Unable to load asset: $key');
    return ByteData.sublistView(Uint8List.fromList(file.codeUnits));
  }

  @override
  Future<String> loadString(String key, {bool cache = true}) async {
    final file = files[key];
    if (file == null) throw FlutterError('Unable to load asset: $key');
    return file;
  }
}

void main() {
  const englishNotes = '- Faster search\n- Dark mode';
  const frenchNotes = '- Recherche plus rapide\n- Mode sombre';

  Future<ReleaseNotesStoreImpl> createStore(
    Map<String, String> files, {
    Map<String, Object> preferences = const {},
  }) async {
    SharedPreferences.setMockInitialValues(preferences);
    return ReleaseNotesStoreImpl(
      _FakeAssetBundle(files),
      await SharedPreferences.getInstance(),
    );
  }

  group('ReleaseNotesStoreImpl.readUnseen', () {
    test('should return the notes in the asked language when they were never shown', () async {
      final store = await createStore({
        'assets/release-notes/en.md': englishNotes,
        'assets/release-notes/fr.md': frenchNotes,
      });

      expect(await store.readUnseen('fr'), frenchNotes);
    });

    test('should fall back to English when the language has no notes file', () async {
      final store = await createStore({'assets/release-notes/en.md': englishNotes});

      expect(await store.readUnseen('vi'), englishNotes);
    });

    test('should fall back to English when the language file is blank', () async {
      final store = await createStore({
        'assets/release-notes/en.md': englishNotes,
        'assets/release-notes/fr.md': ' \n ',
      });

      expect(await store.readUnseen('fr'), englishNotes);
    });

    test('should trim the blank space around the notes', () async {
      final store = await createStore({'assets/release-notes/en.md': '\n$englishNotes\n\n'});

      expect(await store.readUnseen('en'), englishNotes);
    });

    test('should not return notes when the build has no English notes file', () async {
      final store = await createStore({'assets/release-notes/fr.md': frenchNotes});

      expect(await store.readUnseen('fr'), isNull);
    });

    test('should not return notes when the English notes file is blank', () async {
      final store = await createStore({
        'assets/release-notes/en.md': '\n  \n',
        'assets/release-notes/fr.md': frenchNotes,
      });

      expect(await store.readUnseen('fr'), isNull);
    });

    test('should not return notes this device has already shown', () async {
      final store = await createStore(
        {
          'assets/release-notes/en.md': englishNotes,
          'assets/release-notes/fr.md': frenchNotes,
        },
        preferences: {ReleaseNotesStoreImpl.seenNotesKey: englishNotes},
      );

      expect(await store.readUnseen('fr'), isNull);
    });

    test('should return the notes again when the English notes changed since they were shown', () async {
      final store = await createStore(
        {'assets/release-notes/en.md': '- Offline mode'},
        preferences: {ReleaseNotesStoreImpl.seenNotesKey: englishNotes},
      );

      expect(await store.readUnseen('en'), '- Offline mode');
    });
  });

  group('ReleaseNotesStoreImpl.markSeen', () {
    test('should hide the notes in every language once marked as seen', () async {
      final store = await createStore({
        'assets/release-notes/en.md': englishNotes,
        'assets/release-notes/fr.md': frenchNotes,
      });

      await store.markSeen();

      expect(await store.readUnseen('fr'), isNull);
      expect(await store.readUnseen('en'), isNull);
    });

    test('should not store anything when the build has no notes', () async {
      final store = await createStore({});

      await store.markSeen();

      final preferences = await SharedPreferences.getInstance();
      expect(preferences.containsKey(ReleaseNotesStoreImpl.seenNotesKey), isFalse);
    });
  });

  group('ReleaseNotesStoreImpl.readBanner', () {
    test('should return the bytes of the illustration bundled with the build', () async {
      final store = await createStore({ReleaseNotesStoreImpl.bannerAsset: 'png'});

      expect(await store.readBanner(), 'png'.codeUnits);
    });

    test('should not return an illustration when the build has none', () async {
      final store = await createStore({});

      expect(await store.readBanner(), isNull);
    });

    test('should not return an illustration when its file is empty', () async {
      final store = await createStore({ReleaseNotesStoreImpl.bannerAsset: ''});

      expect(await store.readBanner(), isNull);
    });
  });
}
