import 'dart:typed_data';

/// The release notes bundled with the running build and whether this device
/// has shown them yet.
abstract class ReleaseNotesStore {
  /// The notes in [languageCode], else in English. Null when the build has no
  /// notes or this device has shown them already.
  Future<String?> readUnseen(String languageCode);

  /// The illustration drawn above the notes, null when the build has none.
  Future<Uint8List?> readBanner();

  Future<void> markSeen();
}
