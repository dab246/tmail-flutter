import 'package:core/presentation/resources/image_paths.dart';
import 'package:core/presentation/utils/theme_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linagora_design_flutter/twake_ui/twake_ui_colors.dart';
import 'package:tmail_ui_user/features/base/widget/material_text_icon_button.dart';

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('SHOULD keep the default label readable on the default background in ${brightness.name} theme', (tester) async {
      await tester.pumpWidget(MaterialApp(
        theme: ThemeUtils.buildAppTheme(brightness),
        home: Scaffold(
          body: MaterialTextIconButton(
            label: 'Add',
            icon: ImagePaths().icAddIdentity,
            onTap: () {},
          ),
        ),
      ));

      final colors = brightness == Brightness.dark ? TwakeUiColors.dark : TwakeUiColors.light;
      final style = tester.widget<ElevatedButton>(find.byType(ElevatedButton)).style!;

      expect(style.backgroundColor!.resolve({}), colors.action.selected);
      expect(style.foregroundColor!.resolve({}), colors.primary.main);
      expect(tester.widget<Text>(find.text('Add')).style!.color, colors.primary.main);
    });
  }
}
