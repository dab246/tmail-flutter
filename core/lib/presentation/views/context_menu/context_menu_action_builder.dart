import 'package:core/presentation/extensions/theme_colors_extension.dart';
import 'package:core/presentation/utils/theme_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

typedef OnContextMenuActionClick<T> = void Function(T data);

abstract class ContextMenuActionBuilder<T> {
  @protected final Key key;
  @protected final SvgPicture actionIcon;
  @protected final String actionName;
  @protected OnContextMenuActionClick<T>? onContextMenuActionClick;

  ContextMenuActionBuilder(
    this.key,
    this.actionIcon,
    this.actionName);

  void onActionClick(OnContextMenuActionClick<T> onContextMenuActionClick) {
    this.onContextMenuActionClick = onContextMenuActionClick;
  }

  TextStyle actionTextStyle(BuildContext context) {
    return ThemeUtils.defaultTextStyleInterFont.copyWith(
      fontSize: 15,
      color: context.colors.text.primary);
  }

  Widget build();
}