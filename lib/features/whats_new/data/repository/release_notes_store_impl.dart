import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tmail_ui_user/features/whats_new/domain/repository/release_notes_store.dart';

class ReleaseNotesStoreImpl implements ReleaseNotesStore {
  static const String seenNotesKey = 'whats_new.seen_notes';
  static const String _assetFolder = 'assets/release-notes';
  static const String _sourceLanguageCode = 'en';
  static const String bannerAsset = '$_assetFolder/whats-new.png';

  final AssetBundle _assetBundle;
  final SharedPreferences _sharedPreferences;

  ReleaseNotesStoreImpl(this._assetBundle, this._sharedPreferences);

  @override
  Future<String?> readUnseen(String languageCode) async {
    final sourceNotes = await _readNotes(_sourceLanguageCode);
    // The English notes identify a release, so a translation fix or a new build with the same notes never shows them again.
    if (sourceNotes == null ||
        _sharedPreferences.getString(seenNotesKey) == sourceNotes) {
      return null;
    }
    return await _readNotes(languageCode) ?? sourceNotes;
  }

  @override
  Future<Uint8List?> readBanner() async {
    try {
      final banner = await _assetBundle.load(bannerAsset);
      return banner.lengthInBytes == 0 ? null : banner.buffer.asUint8List(banner.offsetInBytes, banner.lengthInBytes);
    } catch (_) {
      // The illustration is optional: a release without one shows the notes alone.
      return null;
    }
  }

  @override
  Future<void> markSeen() async {
    final sourceNotes = await _readNotes(_sourceLanguageCode);
    if (sourceNotes != null) {
      await _sharedPreferences.setString(seenNotesKey, sourceNotes);
    }
  }

  Future<String?> _readNotes(String languageCode) async {
    try {
      final notes =
          (await _assetBundle.loadString('$_assetFolder/$languageCode.md'))
              .trim();
      return notes.isEmpty ? null : notes;
    } catch (_) {
      // A language without its own file falls back to English, and a build without notes shows none.
      return null;
    }
  }
}
