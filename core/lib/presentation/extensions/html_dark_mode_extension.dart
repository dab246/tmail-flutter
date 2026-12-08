import 'package:core/presentation/extensions/color_extension.dart';
import 'package:core/utils/html/html_dark_mode.dart';
import 'package:flutter/material.dart';
import 'package:linagora_design_flutter/twake_ui/twake_ui_colors.dart';

// Read from the target palette: the lerped tokens of a theme animation would reload the email on every frame.
final HtmlDarkModeColors _darkModeColors = (
  text: _cssColor(TwakeUiColors.dark.text.primary),
  link: _cssColor(TwakeUiColors.dark.primary.main),
  quoteBorder: _cssColor(TwakeUiColors.dark.text.secondary),
);

String _cssColor(Color color) {
  if (color.a == 1) return color.toHexTriplet();
  final rgb = [color.r, color.g, color.b].map((c) => (c * 255).round()).join(', ');
  return 'rgba($rgb, ${color.a.toStringAsFixed(2)})';
}

extension HtmlDarkModeExtension on BuildContext {
  /// Email body colours for the dark theme, null in light theme.
  HtmlDarkModeColors? get htmlDarkModeColors {
    if (Theme.of(this).brightness != Brightness.dark) return null;
    return _darkModeColors;
  }

  /// Editor CSS for [html] in dark theme, empty in light theme. It lives in a
  /// stylesheet, so the HTML the editor returns carries no theme colours.
  String htmlEditorThemeCSS(String? html) {
    final darkModeColors = htmlDarkModeColors;
    if (darkModeColors == null) return '';
    return HtmlDarkMode.editorStyleCSS(html ?? '', darkModeColors);
  }

  /// [htmlEditorThemeCSS] wrapped in a style element, empty in light theme.
  String htmlEditorThemeStyleTag(String? html) {
    final css = htmlEditorThemeCSS(html);
    return css.isEmpty ? '' : '<style>$css</style>';
  }
}
