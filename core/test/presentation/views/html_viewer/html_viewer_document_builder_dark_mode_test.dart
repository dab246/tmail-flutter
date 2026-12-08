import 'package:core/presentation/views/html_viewer/html_content_viewer_configuration.dart';
import 'package:core/presentation/views/html_viewer/html_viewer_document_builder.dart';
import 'package:core/utils/html/html_dark_mode.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:html/parser.dart' as html_parser;

void main() {
  const colors = (text: '#E3E3E3', link: '#4DA3FF', quoteBorder: '#9AA0A6');
  const plainHtml = '<p>Hello</p>';
  const coloredHtml = '<p style="color:#333333">Hello</p>';

  String native(String html, {HtmlDarkModeColors? darkModeColors}) =>
      HtmlViewerDocumentBuilder.buildNativeDocument(
        configuration: HtmlContentViewerConfiguration(
          content: HtmlContentViewerContent(html: html),
        ),
        platform: HtmlContentViewerPlatform.mobile,
        isAndroid: true,
        darkModeColors: darkModeColors,
      );

  String web(String html, {HtmlDarkModeColors? darkModeColors}) =>
      HtmlViewerDocumentBuilder.buildWebDocument(
        HtmlWebViewerDocumentInput(
          content: html,
          viewId: 'view',
          widthContent: 390,
          minHeight: 100,
          minWidth: 300,
          darkModeColors: darkModeColors,
        ),
      );

  String ios(String html, {HtmlDarkModeColors? darkModeColors}) =>
      HtmlViewerDocumentBuilder.buildIosDocument(
        content: html,
        darkModeColors: darkModeColors,
      );

  final builders = {'native': native, 'web': web, 'ios': ios};

  group('with the quote toggle on', () {
    final documents = {
      'native': HtmlViewerDocumentBuilder.buildNativeDocument(
        configuration: HtmlContentViewerConfiguration(
          content: const HtmlContentViewerContent(html: plainHtml),
          behavior: HtmlContentViewerBehavior(
            features: {HtmlContentViewerFeature.quoteToggle, HtmlContentViewerFeature.disableScrolling},
          ),
        ),
        platform: HtmlContentViewerPlatform.mobile,
        isAndroid: true,
        darkModeColors: colors,
      ),
      'web': HtmlViewerDocumentBuilder.buildWebDocument(
        const HtmlWebViewerDocumentInput(
          content: plainHtml,
          viewId: 'view',
          widthContent: 390,
          minHeight: 100,
          minWidth: 300,
          enableQuoteToggle: true,
          disableScrolling: true,
          darkModeColors: colors,
        ),
      ),
    };

    documents.forEach((name, document) {
      test('SHOULD keep every style inside a style element in the $name document', () {
        final dom = html_parser.parse(document);
        final styles = dom.querySelectorAll('style').map((e) => e.text).join();

        expect(styles, contains(HtmlDarkMode.darkStyleCSS(colors)));
        for (final element in dom.body!.querySelectorAll('script, style')) {
          element.remove();
        }

        expect(dom.body!.text, isNot(contains('{')));
      });
    });
  });

  group('when the reader asks for the email in light while the app is dark', () {
    final documents = {
      'native': HtmlViewerDocumentBuilder.buildNativeDocument(
        configuration: HtmlContentViewerConfiguration(
          content: const HtmlContentViewerContent(html: plainHtml),
          behavior: HtmlContentViewerBehavior(
            features: {HtmlContentViewerFeature.forceLightContent},
          ),
        ),
        platform: HtmlContentViewerPlatform.mobile,
        isAndroid: true,
        darkModeColors: colors,
      ),
      'web': HtmlViewerDocumentBuilder.buildWebDocument(
        const HtmlWebViewerDocumentInput(
          content: plainHtml,
          viewId: 'view',
          widthContent: 390,
          minHeight: 100,
          minWidth: 300,
          darkModeColors: colors,
          forceLightContent: true,
        ),
      ),
    };

    documents.forEach((name, document) {
      test('SHOULD paint a light sheet behind the $name document', () {
        expect(document, contains(HtmlDarkMode.lightSheetStyleCSS));
        expect(document, isNot(contains(HtmlDarkMode.darkStyleCSS(colors))));
      });
    });
  });

  builders.forEach((name, build) {
    group('$name document', () {
      test('SHOULD add no theme styles in light theme', () {
        final document = build(plainHtml);

        expect(document, isNot(contains(HtmlDarkMode.darkStyleCSS(colors))));
        expect(document, isNot(contains(HtmlDarkMode.lightSheetStyleCSS)));
      });

      test('SHOULD recolour an email without author colours in dark theme', () {
        final document = build(plainHtml, darkModeColors: colors);

        expect(document, contains(HtmlDarkMode.darkStyleCSS(colors)));
        expect(document, isNot(contains(HtmlDarkMode.lightSheetStyleCSS)));
      });

      test('SHOULD force the dark colours over an email with author colours in dark theme', () {
        final document = build(coloredHtml, darkModeColors: colors);

        expect(document, contains(HtmlDarkMode.forcedDarkStyleCSS(colors)));
        expect(document, isNot(contains(HtmlDarkMode.lightSheetStyleCSS)));
      });
    });
  });
}
