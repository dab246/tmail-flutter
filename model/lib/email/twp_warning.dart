import 'dart:convert';

import 'package:equatable/equatable.dart';

const twpMessageHeaderName = 'X-TWP-Message';

enum TwpWarningLevel {
  info,
  warn,
  error;

  static TwpWarningLevel fromValue(String? value) {
    switch (value?.trim().toLowerCase()) {
      case 'warn':
        return TwpWarningLevel.warn;
      case 'error':
        return TwpWarningLevel.error;
      default:
        return TwpWarningLevel.info;
    }
  }
}

class TwpWarning with EquatableMixin {
  static const _levelToken = 'level:';
  static const _codeToken = 'code:';
  static final _whitespace = RegExp(r'\s+');
  static final _nonKeywordCharacter = RegExp(r'[^a-z0-9]+');

  final TwpWarningLevel level;
  final String code;
  final String fallbackText;
  final int index;

  TwpWarning({
    required this.level,
    required this.code,
    required this.fallbackText,
    required this.index,
  });

  factory TwpWarning.parse(String raw, int index) {
    String? level;
    String? code;
    final fallbackTokens = <String>[];
    var parsingMetadata = true;

    for (final token in raw.trim().split(_whitespace)) {
      if (token.isEmpty) continue;
      final normalizedToken = token.toLowerCase();
      if (parsingMetadata && normalizedToken.startsWith(_levelToken)) {
        level = token.substring(_levelToken.length);
      } else if (parsingMetadata && normalizedToken.startsWith(_codeToken)) {
        code = token.substring(_codeToken.length);
      } else {
        parsingMetadata = false;
        fallbackTokens.add(token);
      }
    }

    final normalizedCode = code?.trim();
    return TwpWarning(
      level: TwpWarningLevel.fromValue(level),
      code: normalizedCode?.isNotEmpty == true ? normalizedCode! : 'unknown',
      fallbackText: fallbackTokens.join(' '),
      index: index,
    );
  }

  TwpWarning copyWithIndex(int newIndex) => TwpWarning(
    level: level,
    code: code,
    fallbackText: fallbackText,
    index: newIndex,
  );

  late final String stableId = _buildStableId();

  String _buildStableId() {
    final normalizedCode = code
        .toLowerCase()
        .replaceAll(_nonKeywordCharacter, '-');
    final contentHash = _fnv1a32(
      '${level.name}|$code|$fallbackText',
    ).toRadixString(16);
    return '$normalizedCode-$contentHash';
  }

  @override
  List<Object?> get props => [level, code, fallbackText, index];
}

int _fnv1a32(String value) {
  var hash = 0x811c9dc5;
  for (final byte in utf8.encode(value)) {
    hash ^= byte;
    hash = (hash * 0x01000193) & 0xffffffff;
  }
  return hash;
}

List<TwpWarning> deduplicateTwpWarnings(List<TwpWarning> warnings) {
  final identities = <(TwpWarningLevel, String, String)>{};
  final deduplicated = <TwpWarning>[];

  for (final warning in warnings) {
    final identity = (warning.level, warning.code, warning.fallbackText);
    if (identities.add(identity)) {
      deduplicated.add(warning.copyWithIndex(deduplicated.length));
    }
  }

  return deduplicated;
}
