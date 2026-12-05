import 'package:core/presentation/extensions/theme_colors_extension.dart';
import 'package:core/presentation/resources/fixed_colors.dart';
import 'package:core/presentation/extensions/hex_color_extension.dart';
import 'package:flutter/material.dart';
import 'package:jmap_dart_client/jmap/core/id.dart';
import 'package:jmap_dart_client/jmap/mail/email/keyword_identifier.dart';
import 'package:labels/model/hex_color.dart';
import 'package:labels/model/label.dart';

extension LabelExtension on Label {
  static const String moreLabelId = 'more-btn';

  String get safeDisplayName => displayName ?? '';

  String get safeDescription => description ?? '';

  Color backgroundColor(BuildContext context) {
    if (id?.value == moreLabelId) {
      return context.colors.background.defaultColor;
    } else {
      return color?.value.toColor() ?? context.colors.primary.main;
    }
  }

  Color textColor(BuildContext context) {
    if (id?.value == moreLabelId) {
      return context.colors.text.primary;
    } else if (color == null) {
      return context.colors.primary.contrastText;
    } else {
      return FixedColors.onColored;
    }
  }

  bool get isReadOnly => readOnly == true;

  Label copyWith({
    Id? id,
    KeyWordIdentifier? keyword,
    String? displayName,
    HexColor? color,
    String? description,
    bool? readOnly,
  }) {
    return Label(
      id: id ?? this.id,
      displayName: displayName ?? this.displayName,
      keyword: keyword ?? this.keyword,
      color: color ?? this.color,
      description: description ?? this.description,
      readOnly: readOnly ?? this.readOnly,
    );
  }

  int compareAlphabetically(Label otherLabel) {
    return safeDisplayName
        .toLowerCase()
        .compareTo(otherLabel.safeDisplayName.toLowerCase());
  }
}
