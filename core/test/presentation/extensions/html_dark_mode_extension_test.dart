import 'package:core/presentation/extensions/html_dark_mode_extension.dart';
import 'package:core/presentation/utils/theme_utils.dart';
import 'package:core/utils/html/html_dark_mode.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<BuildContext> pumpTheme(WidgetTester tester, Brightness brightness) async {
    late BuildContext captured;
    await tester.pumpWidget(MaterialApp(
      theme: ThemeUtils.buildAppTheme(brightness),
      home: Builder(builder: (context) {
        captured = context;
        return const SizedBox.shrink();
      }),
    ));
    return captured;
  }

  const plainHtml = '<p>Hello</p>';
  const coloredHtml = '<p style="color:#333333">Hello</p>';

  group('light theme', () {
    testWidgets('SHOULD NOT give email or editor colours', (tester) async {
      final context = await pumpTheme(tester, Brightness.light);

      expect(context.htmlDarkModeColors, isNull);
      expect(context.htmlEditorThemeCSS(plainHtml), isEmpty);
      expect(context.htmlEditorThemeStyleTag(plainHtml), isEmpty);
    });
  });

  group('dark theme', () {
    testWidgets('SHOULD give dark editor styles for content without author colours', (tester) async {
      final context = await pumpTheme(tester, Brightness.dark);
      final colors = context.htmlDarkModeColors!;

      expect(
        context.htmlEditorThemeCSS(plainHtml),
        HtmlDarkMode.editorStyleCSS(plainHtml, colors),
      );
      expect(context.htmlEditorThemeCSS(plainHtml), contains(HtmlDarkMode.darkStyleCSS(colors)));
      expect(context.htmlEditorThemeCSS(null), contains(HtmlDarkMode.darkStyleCSS(colors)));
    });

    testWidgets('SHOULD force the dark colours in the editor for content with author colours', (tester) async {
      final context = await pumpTheme(tester, Brightness.dark);
      final colors = context.htmlDarkModeColors!;

      expect(context.htmlEditorThemeCSS(coloredHtml), contains(HtmlDarkMode.forcedDarkStyleCSS(colors)));
      expect(context.htmlEditorThemeCSS(coloredHtml), isNot(contains(HtmlDarkMode.lightSheetStyleCSS)));
    });

    testWidgets('SHOULD wrap the editor styles in one style element', (tester) async {
      final context = await pumpTheme(tester, Brightness.dark);

      expect(
        context.htmlEditorThemeStyleTag(plainHtml),
        '<style>${context.htmlEditorThemeCSS(plainHtml)}</style>',
      );
    });

    testWidgets('SHOULD keep the alpha of the translucent quote border', (tester) async {
      final context = await pumpTheme(tester, Brightness.dark);

      expect(context.htmlDarkModeColors, (text: '#FFFFFF', link: '#7BBDFF', quoteBorder: 'rgba(255, 255, 255, 0.64)'));
    });

    testWidgets('SHOULD give the final colours while the theme animates to dark', (tester) async {
      final seen = <HtmlDarkModeColors?>{};
      Widget app(Brightness brightness) => MaterialApp(
            theme: ThemeUtils.buildAppTheme(brightness),
            home: Builder(builder: (context) {
              seen.add(context.htmlDarkModeColors);
              return const SizedBox.shrink();
            }),
          );

      await tester.pumpWidget(app(Brightness.light));
      await tester.pumpWidget(app(Brightness.dark));
      for (var frame = 0; frame < 12; frame++) {
        await tester.pump(const Duration(milliseconds: 20));
      }

      expect(seen, {null, (text: '#FFFFFF', link: '#7BBDFF', quoteBorder: 'rgba(255, 255, 255, 0.64)')});
    });
  });
}
