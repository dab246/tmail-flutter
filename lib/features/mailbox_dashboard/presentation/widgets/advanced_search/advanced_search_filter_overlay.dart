import 'package:core/presentation/resources/fixed_colors.dart';
import 'package:core/presentation/extensions/theme_colors_extension.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pointer_interceptor/pointer_interceptor.dart';
import 'package:tmail_ui_user/features/mailbox_dashboard/presentation/widgets/advanced_search/advanced_search_input_form.dart';

class AdvancedSearchFilterOverlay extends StatelessWidget {

  const AdvancedSearchFilterOverlay({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // A dark page swallows the light shadow, so the panel needs a deeper one to lift off.
    final isDark = context.isDarkTheme;
    return PointerInterceptor(
      child: GestureDetector(
        onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
        child: Container(
          constraints: BoxConstraints(
            maxHeight: _getHeightOverlay(context),
          ),
          margin: const EdgeInsetsDirectional.only(top: 2, bottom: 16),
          decoration: BoxDecoration(
            color: context.colors.background.paper,
            borderRadius: const BorderRadius.all(Radius.circular(16)),
            boxShadow: [
              BoxShadow(
                color: FixedColors.shadow.withValues(alpha: isDark ? 0.4 : 0.12),
                blurRadius: 32,
                offset: Offset.zero),
              BoxShadow(
                color: FixedColors.shadow.withValues(alpha: isDark ? 0.24 : 0.06),
                blurRadius: 4,
                offset: Offset.zero),
            ]
          ),
          child: const SingleChildScrollView(
            padding: EdgeInsets.symmetric(vertical: 24, horizontal: 32),
            child: AdvancedSearchInputForm(),
          ),
        ),
      ),
    );
  }

  double _getHeightOverlay(BuildContext context) {
    const double maxHeightTopBar = 80;
    const double paddingBottom = 16;
    final currentHeight = context.height;
    double maxHeightForm = currentHeight - maxHeightTopBar - paddingBottom;
    return maxHeightForm;
  }
}
