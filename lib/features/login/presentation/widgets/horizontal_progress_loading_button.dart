import 'package:core/presentation/extensions/theme_colors_extension.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class HorizontalProgressLoadingButton extends StatelessWidget {
  const HorizontalProgressLoadingButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsetsDirectional.only(bottom: 16, start: 24, end: 24),
      width: context.width,
      height: 48,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: context.colors.primary.main,
          disabledBackgroundColor: context.colors.primary.main,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(10)),
          )
        ),
        onPressed: null,
        child: LinearProgressIndicator(
          color: context.colors.primary.contrastText,
          backgroundColor: context.colors.primary.main
        )
      )
    );
  }
}