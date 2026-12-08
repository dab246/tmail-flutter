import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Colours come from the theme tokens (`context.colors`), never from a
/// hard-coded value, so that the light and dark themes stay complete.
const _sourceRoots = [
  'lib',
  'core/lib',
  'model/lib',
  'contact/lib',
  'forward/lib',
  'rule_filter/lib',
  'fcm/lib',
  'email_recovery/lib',
  'server_settings/lib',
  'scribe/lib',
  'labels/lib',
  'delegation/lib',
  'cozy/lib',
  'workplace/lib',
];

/// The files that define the colours themselves.
const _colorSourceFiles = {
  'core/lib/presentation/extensions/color_extension.dart',
  'core/lib/presentation/utils/theme_utils.dart',
  'core/lib/presentation/resources/fixed_colors.dart',
  'core/lib/presentation/extensions/theme_colors_extension.dart',
};

const _allowlistPath = 'test/fixtures/hard_coded_color_allowlist.txt';

// The design system dialog style carries fixed light colours, use `context.dialogStyle`.
final _hardCodedColor = RegExp(r'LinagoraDialogStyle\.material\(|AppColor\.|\b(?:Cupertino)?Colors\.(?!transparent\b)\w|\bColor(?:\(0x|\.from(?:ARGB|RGBO)\()');

bool _isGenerated(String path) =>
    path.endsWith('.g.dart') || path.endsWith('.freezed.dart') || path.contains('/l10n/');

bool _hasHardCodedColor(File file) => file
    .readAsLinesSync()
    .where((line) => !line.trimLeft().startsWith('//'))
    .any(_hardCodedColor.hasMatch);

bool _isCheckedSource(FileSystemEntity entity) =>
    entity is File &&
    entity.path.endsWith('.dart') &&
    !_isGenerated(entity.path) &&
    !_colorSourceFiles.contains(entity.path);

Iterable<File> _sourceFiles() => _sourceRoots
    .map(Directory.new)
    .where((root) => root.existsSync())
    .expand((root) => root.listSync(recursive: true))
    .where(_isCheckedSource)
    .cast<File>();

Set<String> _filesWithHardCodedColors() =>
    _sourceFiles().where(_hasHardCodedColor).map((file) => file.path).toSet();

Set<String> _allowlist() => File(_allowlistPath)
    .readAsLinesSync()
    .map((line) => line.trim())
    .where((line) => line.isNotEmpty && !line.startsWith('#'))
    .toSet();

void main() {
  test('no file outside the allowlist hard-codes a colour', () {
    final offenders = _filesWithHardCodedColors().difference(_allowlist()).toList()..sort();

    expect(offenders, isEmpty,
        reason: 'Use context.colors instead of AppColor, Colors or a Color literal');
  });

  test('the allowlist lists only files that still hard-code a colour', () {
    final cleaned = _allowlist().difference(_filesWithHardCodedColors()).toList()..sort();

    expect(cleaned, isEmpty, reason: 'Remove these migrated files from $_allowlistPath');
  });

  test('the pattern ignores transparent and catches every hard-coded form', () {
    expect(
      [
        'color: Colors.transparent,',
        'color: AppColor.primaryColor,',
        'color: Colors.white,',
        'color: Color(0xFF000000),',
        'color: context.colors.divider,',
        'color: Color.fromRGBO(0, 0, 0, 0.4),',
        'color: Color.fromARGB(255, 0, 0, 0),',
        'color: CupertinoColors.white,',
        'return Color(int.parse(hex, radix: 16));',
        'final HexColor color = HexColor(hex);',
      ].map(_hardCodedColor.hasMatch),
      [false, true, true, true, false, true, true, true, false, false],
    );
  });
}
