import 'package:core/presentation/extensions/color_extension.dart';
import 'package:flutter/material.dart';

/// Colours that stay the same in the light and dark themes.
class FixedColors {
  const FixedColors._();

  /// Base of drop shadows, which stay black on dark surfaces too.
  static const Color shadow = Colors.black;

  /// Text or icons drawn on a saturated colour (avatar, label, badge).
  static const Color onColored = Colors.white;

  /// Default colour offered by the text colour picker.
  static const Color pickerDefault = Colors.black;

  /// Colours offered by the text colour picker.
  static List<Color> get pickerPalette => AppColor.listColorsPicker;

  /// Colours offered for labels and other user-coloured items.
  static const List<Color> labelPalette = [
    Color(0xFF273891),
    Color(0xFF7E57E3),
    Color(0xFF9E83E8),
    Color(0xFF617ADB),
    Color(0xFF4896E5),
    Color(0xFF038199),
    Color(0xFF457D6C),
    Color(0xFF1EBBCC),
    Color(0xFF51B588),
    Color(0xFFE0465C),
    Color(0xFFED20A4),
    Color(0xFFED768D),
    Color(0xFFB85B17),
    Color(0xFFBA8144),
    Color(0xFFED916B),
    Color(0xFFEDA91D),
    Color(0xFFEDC661),
    Color(0xFF131326),
    Color(0xFF2C2C42),
    Color(0xFF646580),
  ];

  /// Default colour of the custom colour picker.
  static const Color customColorDefault = Colors.blue;

  /// Rainbow ring of the custom colour button.
  static const List<Color> customColorGradient = [
    Color(0xFFFB2C36),
    Color(0xFFAD46FF),
    Color(0xFF2B7FFF),
  ];

  static List<List<Color>> get avatarGradients => AppColor.mapGradientColor;

  /// Avatar fill when the sender has no gradient.
  static const Color avatarFallback = AppColor.colorAvatar;

  /// Brand colour of the AI sparkle icon.
  static const Color aiSparkle = Color(0xFF00B7FF);

  /// The AI scribe bar gradient is a brand fill, the same in both themes.
  static const List<Color> aiScribeGradient = [
    Color.fromRGBO(0, 183, 255, 0.90),
    Color.fromRGBO(224, 109, 209, 0.90),
    Color.fromRGBO(232, 167, 138, 0.90),
  ];

  /// Fill of the AI action tag.
  static const Color aiActionTag = AppColor.aiActionTag;

  /// Search match highlight, with its text colour kept dark for contrast in both themes.
  static const Color searchHighlight = Color(0xFFFFD740);
  static const Color onSearchHighlight = Color(0xDE000000);

  /// The download taskbar stays dark in both themes.
  static const Color snackBarBackground = Color(0xFF343438);
  static const Color snackBarDivider = Colors.grey;

  /// Email content keeps a light page in both themes, so editor defaults stay black on white.
  static const Color contentText = Colors.black;
  static const Color contentBackground = Colors.white;
}
