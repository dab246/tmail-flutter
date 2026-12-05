
import 'package:core/presentation/extensions/theme_colors_extension.dart';
import 'package:core/presentation/utils/theme_utils.dart';
import 'package:flutter/material.dart';

class TitleComposerWidgetStyle {
  static TextStyle textStyle(BuildContext context) => ThemeUtils.textStyleHeadingHeadingSmall(
    color: context.colors.text.primary
  );
}