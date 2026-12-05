import 'package:core/presentation/extensions/theme_colors_extension.dart';
import 'package:core/presentation/utils/responsive_utils.dart';
import 'package:core/presentation/utils/theme_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get/get.dart';
import 'package:tmail_ui_user/features/manage_account/presentation/appearance/widgets/appearance_theme_mode_picker.dart';
import 'package:tmail_ui_user/features/manage_account/presentation/base/setting_detail_view_builder.dart';
import 'package:tmail_ui_user/features/manage_account/presentation/menu/settings_utils.dart';
import 'package:tmail_ui_user/features/manage_account/presentation/model/account_menu_item.dart';
import 'package:tmail_ui_user/features/manage_account/presentation/widgets/setting_explanation_widget.dart';
import 'package:tmail_ui_user/features/manage_account/presentation/widgets/setting_header_widget.dart';

class AppearanceView extends ConsumerWidget {
  const AppearanceView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final responsiveUtils = Get.find<ResponsiveUtils>();
    final isWebDesktop = responsiveUtils.isWebDesktop(context);
    return SettingDetailViewBuilder(
      responsiveUtils: responsiveUtils,
      child: Container(
        decoration: SettingsUtils.getBoxDecorationForContent(context, responsiveUtils),
        width: double.infinity,
        padding: responsiveUtils.isDesktop(context)
            ? const EdgeInsets.symmetric(vertical: 30, horizontal: 22)
            : null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (isWebDesktop)
              SettingHeaderWidget(
                menuItem: AccountMenuItem.appearance,
                textStyle: ThemeUtils.textStyleInter600().copyWith(
                  color: context.colors.text.primary,
                ),
                padding: EdgeInsets.zero,
              )
            else
              const SettingExplanationWidget(
                menuItem: AccountMenuItem.appearance,
                padding: EdgeInsetsDirectional.only(start: 16, end: 16, bottom: 16),
                isCenter: true,
                textAlign: TextAlign.center,
              ),
            Padding(
              padding: isWebDesktop
                  ? const EdgeInsets.only(top: 24)
                  : const EdgeInsets.symmetric(horizontal: 16),
              child: const AppearanceThemeModePicker(),
            ),
          ],
        ),
      ),
    );
  }
}
