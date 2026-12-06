import 'package:html/dom.dart';
import 'package:html/parser.dart' as html_parser;

/// CSS colours (e.g. `#E3E3E3`) the email viewer uses in dark theme.
typedef HtmlDarkModeColors = ({String text, String link, String quoteBorder});

/// Adapts an email body to the dark theme without touching the email itself.
class HtmlDarkMode {
  const HtmlDarkMode._();

  static const _colorAttributes = ['bgcolor', 'color', 'background', 'text', 'link'];
  static const _colorProperties = ['color', 'background', 'background-color', 'background-image'];
  static final _whitespace = RegExp(r'\s+');

  /// Whether the author styled colours, so only forced colours keep text readable.
  static bool hasAuthorColors(String html) {
    final document = html_parser.parse(html);
    return document.querySelectorAll('*').any(_hasColorStyling);
  }

  /// Dark styles, forced over the author's own colours when the email sets
  /// any. [forceLight], or author colours marked `!important` that would win
  /// over the forced ones, give a light "sheet" instead.
  static String styleCSS(
    String html,
    HtmlDarkModeColors colors, {
    bool forceLight = false,
  }) {
    if (forceLight) return lightSheetStyleCSS;
    final elements = html_parser.parse(html).querySelectorAll('*');
    if (elements.any(_hasImportantColor)) return lightSheetStyleCSS;
    return elements.any(_hasColorStyling)
        ? forcedDarkStyleCSS(colors)
        : darkStyleCSS(colors);
  }

  /// Editor styles: the web and mobile editors set their own text colour
  /// and, in web fullscreen, a white editing area, so both follow the body instead.
  static String editorStyleCSS(String html, HtmlDarkModeColors colors) =>
      '${styleCSS(html, colors)} #editor, .note-frame, .note-frame .note-editable { color: inherit; }'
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

  // Author colours are tuned for white paper, so they all give way to the theme. Images keep theirs.
  static String forcedDarkStyleCSS(HtmlDarkModeColors colors) => '''
    ${darkStyleCSS(colors)}
    html, body, body * {
      color: ${colors.text} !important;
      background-color: transparent !important;
      background-image: none !important;
    }
    body a, body a * {
      color: ${colors.link} !important;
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
    return style != null &&
        style.withoutCssComments
            .split(';')
            .map((declaration) => declaration.split(':').first.trim().toLowerCase())
            .any(_colorProperties.contains);
  }

  static bool _hasImportantColor(Element element) {
    final css = element.localName == 'style' ? element.text : element.attributes['style'];
    if (css == null) return false;
    // A rule's last declaration may end at `}` with no `;`.
    for (final declaration in css.withoutCssComments.toLowerCase().replaceAll('}', ';').split(';')) {
      final property = declaration.split(':').first.split('{').last.trim();
      final isImportant = declaration.replaceAll(_whitespace, '').contains('!important');
      if (_colorProperties.contains(property) && isImportant) return true;
    }
    return false;
  }
}

extension on String {
  // Plain index scan keeps hostile input linear. An unclosed comment runs to the end, as in CSS.
  String get withoutCssComments {
    final buffer = StringBuffer();
    var start = 0;
    while (true) {
      final open = indexOf('/*', start);
      if (open < 0) break;
      buffer.write(substring(start, open));
      final close = indexOf('*/', open + 2);
      if (close < 0) return buffer.toString();
      start = close + 2;
    }
    buffer.write(substring(start));
    return buffer.toString();
  }
}
