import 'package:core/presentation/extensions/theme_colors_extension.dart';
import 'package:core/presentation/utils/theme_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linagora_design_flutter/dialog/linagora_dialog_style.dart';
import 'package:linagora_design_flutter/twake_ui/twake_ui_colors.dart';

void main() {
  Future<BuildContext> pumpContext(WidgetTester tester, Brightness brightness) async {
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

  group('ThemeColorsExtension.dialogStyle', () {
    for (final brightness in Brightness.values) {
      final colors = brightness == Brightness.dark ? TwakeUiColors.dark : TwakeUiColors.light;

      testWidgets('SHOULD paint the dialog with the ${brightness.name} theme tokens', (tester) async {
        final style = (await pumpContext(tester, brightness)).dialogStyle;

        expect(style.surfaceColor, colors.background.paper);
        expect(style.dividerColor, colors.divider);
        expect(style.titleTextStyle.color, colors.text.primary);
        expect(style.messageTextStyle.color, colors.text.primary);
        expect(style.iconColor, colors.text.icon);
      });
    }

    testWidgets('SHOULD keep the design system typography and spacing', (tester) async {
      final material = LinagoraDialogStyle.material();
      final style = (await pumpContext(tester, Brightness.dark)).dialogStyle;

      expect(style.titleTextStyle.fontSize, material.titleTextStyle.fontSize);
      expect(style.titleTextStyle.fontWeight, material.titleTextStyle.fontWeight);
      expect(style.messageTextStyle.fontSize, material.messageTextStyle.fontSize);
      expect(style.contentPadding, material.contentPadding);
      expect(style.maxWidth, material.maxWidth);
      expect(style.primaryActionColor, material.primaryActionColor);
    });
  });
}
