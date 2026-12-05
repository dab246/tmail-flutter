import 'package:html/dom.dart';
import 'package:html/parser.dart' as html_parser;

/// CSS colours (e.g. `#E3E3E3`) the email viewer uses in dark theme.
typedef HtmlDarkModeColors = ({String text, String link, String quoteBorder});

/// Adapts an email body to the dark theme without touching the email itself.
class HtmlDarkMode {
  const HtmlDarkMode._();

  static const _colorAttributes = ['bgcolor', 'color', 'background', 'text', 'link'];
  static const _colorProperties = ['color', 'background', 'background-color', 'background-image'];

  /// Whether the author styled colours, so recolouring could hide text.
  static bool hasAuthorColors(String html) {
    final document = html_parser.parse(html);
    return document.querySelectorAll('*').any(_hasColorStyling);
  }

  /// Dark styles when the email has no colours of its own, otherwise a light
  /// "sheet" that keeps the author's colours readable. [forceLight] always
  /// gives the sheet, for a reader who asked to see the email in light.
  static String styleCSS(
    String html,
    HtmlDarkModeColors colors, {
    bool forceLight = false,
  }) =>
      forceLight || hasAuthorColors(html)
          ? lightSheetStyleCSS
          : darkStyleCSS(colors);

  /// Editor styles: the web editor sets its own text colour and, in
  /// fullscreen, a white editing area, so both follow the body instead.
  static String editorStyleCSS(String html, HtmlDarkModeColors colors) =>
      '${styleCSS(html, colors)} .note-frame, .note-frame .note-editable { color: inherit; }'
      ' .note-frame .note-editable { background-color: transparent !important; }';

  // Body colour attributes lose to any stylesheet rule, so skip the ones the author set.
  // `:where` keeps specificity at zero so the author's own `body` rules still win.
  static const String lightSheetStyleCSS = '''
    :where(body:not([bgcolor])) {
      background-color: #FFFFFF;
    }
    :where(body:not([text])) {
      color: #000000;
    }
  ''';

  static String darkStyleCSS(HtmlDarkModeColors colors) => '''
    body {
      background-color: transparent;
      color: ${colors.text};
    }
    a, a:link, a:visited, a:active {
      color: ${colors.link};
    }
    blockquote {
      border-color: ${colors.quoteBorder} !important;
    }
  ''';

  static bool _hasColorStyling(Element element) {
    if (element.localName == 'style') {
      final css = element.text.toLowerCase();
      return css.contains('color') || css.contains('background');
    }
    if (_colorAttributes.any(element.attributes.containsKey)) {
      return true;
    }
    final style = element.attributes['style'];
    return style != null && _declaresColor(style);
  }

  static bool _declaresColor(String style) => _withoutComments(style)
      .split(';')
      .map((declaration) => declaration.split(':').first.trim().toLowerCase())
      .any(_colorProperties.contains);

  // Plain index scan keeps hostile input linear. An unclosed comment runs to the end, as in CSS.
  static String _withoutComments(String css) {
    final buffer = StringBuffer();
    var start = 0;
    while (true) {
      final open = css.indexOf('/*', start);
      if (open < 0) break;
      buffer.write(css.substring(start, open));
      final close = css.indexOf('*/', open + 2);
      if (close < 0) return buffer.toString();
      start = close + 2;
    }
    buffer.write(css.substring(start));
    return buffer.toString();
  }
}
