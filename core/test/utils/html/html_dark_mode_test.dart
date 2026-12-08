import 'package:core/utils/html/html_dark_mode.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('SHOULD give the light sheet when the reader forces light', () {
    const colors = (text: '#E3E3E3', link: '#4DA3FF', quoteBorder: '#9AA0A6');

    expect(
      HtmlDarkMode.styleCSS('<p>Hello</p>', colors, forceLight: true),
      HtmlDarkMode.lightSheetStyleCSS,
    );
  });

  const colors = (text: '#E3E3E3', link: '#4DA3FF', quoteBorder: '#9AA0A6');

  group('HtmlDarkMode.hasAuthorColors', () {
    test('should be false for plain text and structural markup', () {
      expect(HtmlDarkMode.hasAuthorColors('<p>Hello <b>there</b></p>'), isFalse);
      expect(
        HtmlDarkMode.hasAuthorColors('<div style="margin: 0; font-size: 14px">Hi</div>'),
        isFalse,
      );
      expect(HtmlDarkMode.hasAuthorColors('<style>p { margin: 0 }</style><p>Hi</p>'), isFalse);
    });

    test('should be true for inline colour declarations', () {
      expect(HtmlDarkMode.hasAuthorColors('<span style="color:red">Hi</span>'), isTrue);
      expect(
        HtmlDarkMode.hasAuthorColors('<table><tr><td style="padding: 4px; Background-Color : #fff">Hi</td></tr></table>'),
        isTrue,
      );
      expect(
        HtmlDarkMode.hasAuthorColors('<div style="background:url(a.png)">Hi</div>'),
        isTrue,
      );
    });

    test('should be true for legacy colour attributes', () {
      expect(HtmlDarkMode.hasAuthorColors('<table bgcolor="#eee"><tr><td>x</td></tr></table>'), isTrue);
      expect(HtmlDarkMode.hasAuthorColors('<font color="blue">Hi</font>'), isTrue);
      expect(HtmlDarkMode.hasAuthorColors('<body text="#333">Hi</body>'), isTrue);
    });

    test('should be true for colours declared in a style element', () {
      expect(HtmlDarkMode.hasAuthorColors('<style>.x { color: #333 }</style><p class="x">Hi</p>'), isTrue);
    });

    test('should see a colour declaration behind a CSS comment', () {
      expect(HtmlDarkMode.hasAuthorColors('<p style="/*keep*/ color:#000000">Hi</p>'), isTrue);
      expect(HtmlDarkMode.hasAuthorColors('<p style="margin:0; /* color:red */">Hi</p>'), isFalse);
      expect(HtmlDarkMode.hasAuthorColors('<p style="margin:0; /* color:red">Hi</p>'), isFalse);
    });

    test('should not mistake properties that merely contain "color"', () {
      expect(
        HtmlDarkMode.hasAuthorColors('<div style="border-color-ish: 1; text-decoration: underline">Hi</div>'),
        isFalse,
      );
    });
  });

  group('HtmlDarkMode.styleCSS', () {
    test('should recolour an email without author colours', () {
      final css = HtmlDarkMode.styleCSS('<p>Hi</p>', colors);

      expect(css, contains('color: #E3E3E3'));
      expect(css, contains('color: #4DA3FF'));
      expect(css, contains('background-color: transparent'));
    });

    test('should force the dark colours over an email with author colours', () {
      final css = HtmlDarkMode.styleCSS('<p style="color:#333">Hi</p>', colors);

      expect(css, HtmlDarkMode.forcedDarkStyleCSS(colors));
      expect(css, contains('color: #E3E3E3 !important'));
      expect(css, contains('color: #4DA3FF !important'));
      expect(css, contains('background-color: transparent !important'));
      expect(css, isNot(contains(HtmlDarkMode.lightSheetStyleCSS)));
    });

    test('should drop author background images under the forced colours', () {
      final css = HtmlDarkMode.styleCSS(
        '<p style="color:#111;background-image:linear-gradient(white,white)">Hi</p>',
        colors,
      );

      expect(css, contains('background-image: none !important'));
    });

    test('should give the light sheet when an inline author colour is important', () {
      final css = HtmlDarkMode.styleCSS(
        '<p style="color:#111 !important;background-color:#fff">Hi</p>',
        colors,
      );

      expect(css, HtmlDarkMode.lightSheetStyleCSS);
    });

    test('should give the light sheet when a style element colour is important', () {
      final css = HtmlDarkMode.styleCSS(
        '<style>.note{color:#111 !important}</style><p class="note">Hi</p>',
        colors,
      );

      expect(css, HtmlDarkMode.lightSheetStyleCSS);
    });

    test('should give the light sheet when the important marker has whitespace', () {
      expect(HtmlDarkMode.styleCSS('<p style="color:#111 ! important">Hi</p>', colors), HtmlDarkMode.lightSheetStyleCSS);
    });

    test('should give the light sheet when an important colour is the last declaration of a later rule', () {
      expect(
        HtmlDarkMode.styleCSS('<style>.pad{margin:0}#mail p{color:#111!important}</style><p>Hi</p>', colors),
        HtmlDarkMode.lightSheetStyleCSS,
      );
    });

    test('should reset an author background on the html root under the forced colours', () {
      final css = HtmlDarkMode.styleCSS('<style>html{background:#fff}</style><p>Hi</p>', colors);

      expect(css, HtmlDarkMode.forcedDarkStyleCSS(colors));
      expect(css, contains('html, body, body * {'));
    });

    test('SHOULD NOT give the light sheet when only a non-colour declaration is important', () {
      final css = HtmlDarkMode.styleCSS(
        '<p style="font-size:12px !important;color:#333">Hi</p>',
        colors,
      );

      expect(css, HtmlDarkMode.forcedDarkStyleCSS(colors));
    });

    test('SHOULD NOT force colours over an email without author colours', () {
      expect(HtmlDarkMode.styleCSS('<p>Hi</p>', colors), HtmlDarkMode.darkStyleCSS(colors));
    });

    // Any author `body` rule must outrank the light sheet, so every selector stays zero-specificity.
    test('should keep every light sheet selector at zero specificity', () {
      final selectors = RegExp(r'([^{}]+)\{')
          .allMatches(HtmlDarkMode.lightSheetStyleCSS)
          .map((match) => match.group(1)!.trim())
          .toList();

      expect(selectors, [':where(body:not([bgcolor]))', ':where(body:not([text]))']);
    });
  });

  group('HtmlDarkMode.editorStyleCSS', () {
    const editingAreaRules = ' #editor, .note-frame, .note-frame .note-editable { color: inherit; }'
        ' .note-frame .note-editable { background-color: transparent !important; }';

    test('should let the editing area show the dark body', () {
      expect(
        HtmlDarkMode.editorStyleCSS('<p>Hi</p>', colors),
        HtmlDarkMode.darkStyleCSS(colors) + editingAreaRules,
      );
    });

    test('should let the editing area force the dark colours for content with author colours', () {
      expect(
        HtmlDarkMode.editorStyleCSS('<p style="color:#333">Hi</p>', colors),
        HtmlDarkMode.forcedDarkStyleCSS(colors) + editingAreaRules,
      );
    });
  });
}
