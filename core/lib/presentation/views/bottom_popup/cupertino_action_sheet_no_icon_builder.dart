import 'package:core/presentation/extensions/theme_colors_extension.dart';
import 'package:core/presentation/utils/theme_utils.dart';
import 'package:flutter/material.dart';

typedef OnCupertinoActionSheetNoIconActionClick<T> = void Function(T data);

abstract class CupertinoActionSheetNoIconBuilder<T> {
  @protected
  final Key? key;
  @protected
  final String actionName;
  @protected
  OnCupertinoActionSheetNoIconActionClick<T>? onCupertinoActionSheetActionClick;

  CupertinoActionSheetNoIconBuilder(
    this.actionName,
    {
      this.key,
    }
  );

  void onActionClick(OnCupertinoActionSheetNoIconActionClick<T> onCupertinoActionSheetActionClick) {
    this.onCupertinoActionSheetActionClick = onCupertinoActionSheetActionClick;
  }

  TextStyle actionTextStyle(BuildContext context, {TextStyle? textStyle}) {
    return textStyle ??
        ThemeUtils.defaultTextStyleInterFont.copyWith(
          fontSize: 17,
          color: context.colors.text.primary,
        );
  }

  Widget build();
}