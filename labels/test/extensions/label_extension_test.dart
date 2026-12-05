import 'package:core/presentation/resources/fixed_colors.dart';
import 'package:core/presentation/utils/theme_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jmap_dart_client/jmap/core/id.dart';
import 'package:labels/extensions/label_extension.dart';
import 'package:labels/model/hex_color.dart';
import 'package:labels/model/label.dart';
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

  for (final brightness in Brightness.values) {
    final colors = brightness == Brightness.dark ? TwakeUiColors.dark : TwakeUiColors.light;

    testWidgets('SHOULD pair primary with its contrast text for a label without color in ${brightness.name} theme', (tester) async {
      final context = await pumpContext(tester, brightness);
      final label = Label(id: Id('label-1'), displayName: 'Work');

      expect(label.backgroundColor(context), colors.primary.main);
      expect(label.textColor(context), colors.primary.contrastText);
    });

    testWidgets('SHOULD keep fixed white text on a user-picked color in ${brightness.name} theme', (tester) async {
      final context = await pumpContext(tester, brightness);
      final label = Label(id: Id('label-2'), displayName: 'Home', color: HexColor('#123456'));

      expect(label.backgroundColor(context), const Color(0xFF123456));
      expect(label.textColor(context), FixedColors.onColored);
    });
  }
}
