
import 'package:core/core.dart';
import 'package:flutter/material.dart';

class IdentityInputDecorationBuilder extends InputDecorationBuilder {

  @override
  InputDecoration build(BuildContext context) {
    return InputDecoration(
      enabledBorder: enabledBorder ?? OutlineInputBorder(
        borderRadius: const BorderRadius.all(Radius.circular(10)),
        borderSide: BorderSide(width: 1, color: context.colors.border.main)),
      focusedBorder: enabledBorder ?? OutlineInputBorder(
        borderRadius: const BorderRadius.all(Radius.circular(10)),
        borderSide: BorderSide(width: 1, color: context.colors.primary.main)),
      errorBorder: errorBorder ?? OutlineInputBorder(
        borderRadius: const BorderRadius.all(Radius.circular(10)),
        borderSide: BorderSide(width: 1, color: context.colors.error.main)),
      focusedErrorBorder: errorBorder ?? OutlineInputBorder(
          borderRadius: const BorderRadius.all(Radius.circular(10)),
          borderSide: BorderSide(width: 1, color: context.colors.error.main)),
      prefixText: prefixText,
      labelText: labelText,
      floatingLabelBehavior: FloatingLabelBehavior.never,
      labelStyle: labelStyle ?? ThemeUtils.defaultTextStyleInterFont.copyWith(color: context.colors.text.primary, fontSize: 16),
      hintText: hintText,
      isDense: true,
      hintStyle: hintStyle ?? ThemeUtils.defaultTextStyleInterFont.copyWith(color: context.colors.text.secondary, fontSize: 16),
      contentPadding: contentPadding ?? const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      errorText: errorText?.isNotEmpty == true ? errorText : null,
      errorStyle: errorTextStyle ?? ThemeUtils.defaultTextStyleInterFont.copyWith(color: context.colors.error.main, fontSize: 13),
      filled: true,
      fillColor: errorText?.isNotEmpty == true
          ? context.colors.error.main.withValues(alpha: 0.08)
          : context.colors.background.paper,
    );
  }
}