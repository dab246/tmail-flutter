import 'package:core/presentation/extensions/theme_colors_extension.dart';
import 'package:core/presentation/resources/fixed_colors.dart';
import 'package:core/presentation/resources/image_paths.dart';
import 'package:core/presentation/utils/theme_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_portal/flutter_portal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:tmail_ui_user/features/base/widget/tmail_drop_down_widget.dart';
import 'package:tmail_ui_user/features/manage_account/presentation/providers/appearance_provider.dart';
import 'package:tmail_ui_user/main/localizations/app_localizations.dart';

typedef OnSelectThemeModeAction = void Function(ThemeMode themeMode);

/// Display mode dropdown, opened below its button like the language picker.
class AppearanceThemeModePicker extends ConsumerStatefulWidget {
  const AppearanceThemeModePicker({super.key});

  static const dropDownKey = ValueKey('appearance_theme_mode_dropdown');

  static ValueKey<String> itemKey(ThemeMode themeMode) =>
      ValueKey('appearance_theme_mode_${themeMode.name}');

  @override
  ConsumerState<AppearanceThemeModePicker> createState() =>
      _AppearanceThemeModePickerState();
}

class _AppearanceThemeModePickerState extends ConsumerState<AppearanceThemeModePicker> {
  static const double _maxWidth = 512;

  final _imagePaths = Get.find<ImagePaths>();

  bool _isMenuVisible = false;

  @override
  Widget build(BuildContext context) {
    final appLocalizations = AppLocalizations.of(context);
    final selectedThemeMode = ref.watch(appearanceProvider);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          appLocalizations.displayMode,
          style: ThemeUtils.textStyleInter600().copyWith(
            fontSize: 16,
            height: 24 / 16,
            color: context.colors.text.primary,
          ),
        ),
        const SizedBox(height: 12),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _maxWidth),
          child: PortalTarget(
            visible: _isMenuVisible,
            portalFollower: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _setMenuVisible(false),
            ),
            child: PortalTarget(
              visible: _isMenuVisible,
              anchor: const Aligned(
                follower: Alignment.topLeft,
                target: Alignment.bottomLeft,
                widthFactor: 1,
              ),
              portalFollower: _ThemeModeMenu(
                imagePaths: _imagePaths,
                selectedThemeMode: selectedThemeMode,
                onSelectThemeMode: _selectThemeMode,
              ),
              child: SizedBox(
                width: double.infinity,
                child: TMailDropDownWidget(
                  key: AppearanceThemeModePicker.dropDownKey,
                  text: selectedThemeMode.label(appLocalizations),
                  dropDownIcon: _imagePaths.icDropDown,
                  backgroundColor: _isMenuVisible ? context.colors.action.selected : null,
                  onTap: () => _setMenuVisible(true),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _selectThemeMode(ThemeMode themeMode) {
    _setMenuVisible(false);
    ref.read(appearanceProvider.notifier).select(themeMode);
  }

  void _setMenuVisible(bool visible) => setState(() => _isMenuVisible = visible);
}

class _ThemeModeMenu extends StatelessWidget {
  final ImagePaths imagePaths;
  final ThemeMode selectedThemeMode;
  final OnSelectThemeModeAction onSelectThemeMode;

  const _ThemeModeMenu({
    required this.imagePaths,
    required this.selectedThemeMode,
    required this.onSelectThemeMode,
  });

  @override
  Widget build(BuildContext context) {
    final appLocalizations = AppLocalizations.of(context);
    return Container(
      margin: const EdgeInsets.only(top: 4),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: context.colors.background.paper,
        borderRadius: const BorderRadius.all(Radius.circular(16)),
        boxShadow: [
          BoxShadow(
            color: FixedColors.shadow.withValues(alpha: 0.3),
            blurRadius: 2,
            offset: const Offset(0, 1),
          ),
          BoxShadow(
            color: FixedColors.shadow.withValues(alpha: 0.15),
            blurRadius: 6,
            spreadRadius: 2,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final themeMode in const [ThemeMode.light, ThemeMode.dark, ThemeMode.system])
            _ThemeModeItem(
              key: AppearanceThemeModePicker.itemKey(themeMode),
              label: themeMode.label(appLocalizations),
              isSelected: themeMode == selectedThemeMode,
              checkedIcon: imagePaths.icChecked,
              onTap: () => onSelectThemeMode(themeMode),
            ),
        ],
      ),
    );
  }
}

class _ThemeModeItem extends StatelessWidget {
  final String label;
  final bool isSelected;
  final String checkedIcon;
  final VoidCallback onTap;

  const _ThemeModeItem({
    super.key,
    required this.label,
    required this.isSelected,
    required this.checkedIcon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected ? context.colors.action.selected : Colors.transparent,
      borderRadius: const BorderRadius.all(Radius.circular(8)),
      child: InkWell(
        onTap: onTap,
        borderRadius: const BorderRadius.all(Radius.circular(8)),
        hoverColor: context.colors.divider.withValues(alpha: 0.6),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          height: 48,
          child: Row(children: [
            Expanded(
              child: Text(
                label,
                style: ThemeUtils.textStyleBodyBody2(color: context.colors.text.primary),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (isSelected)
              SvgPicture.asset(checkedIcon, width: 20, height: 20),
          ]),
        ),
      ),
    );
  }
}

extension ThemeModeLabelExtension on ThemeMode {
  String label(AppLocalizations appLocalizations) => switch (this) {
        ThemeMode.light => appLocalizations.themeLight,
        ThemeMode.dark => appLocalizations.themeDark,
        ThemeMode.system => appLocalizations.themeSystem,
      };
}
