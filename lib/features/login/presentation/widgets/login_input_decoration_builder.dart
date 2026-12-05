
import 'package:core/core.dart';
import 'package:flutter/material.dart';

class LoginInputDecorationBuilder extends InputDecorationBuilder {

  @override
  InputDecoration build(BuildContext context) {
    return InputDecoration(
      enabledBorder: enabledBorder ?? OutlineInputBorder(
        borderRadius: const BorderRadius.all(Radius.circular(10)),
        borderSide: BorderSide(width: 1, color: context.colors.border.main)),
      focusedBorder:  focusBorder ?? OutlineInputBorder(
        borderRadius: const BorderRadius.all(Radius.circular(10)),
        borderSide: BorderSide(width: 2, color: context.colors.primary.main)),
      errorBorder: OutlineInputBorder(
        borderRadius: const BorderRadius.all(Radius.circular(10)),
        borderSide: BorderSide(width: 1, color: context.colors.error.main)),
      prefixText: prefixText,
      labelText: labelText,
      floatingLabelBehavior: FloatingLabelBehavior.never,
      labelStyle: labelStyle ?? ThemeUtils.defaultTextStyleInterFont.copyWith(color: context.colors.text.secondary, fontSize: 16),
      hintText: hintText,
      hintStyle: hintStyle ?? ThemeUtils.defaultTextStyleInterFont.copyWith(color: context.colors.text.secondary, fontSize: 16),
      contentPadding: contentPadding ?? const EdgeInsetsDirectional.only(start: 25, top: 15, bottom: 15, end: 25),
      filled: true,
      fillColor: context.colors.border.main);
  }
}