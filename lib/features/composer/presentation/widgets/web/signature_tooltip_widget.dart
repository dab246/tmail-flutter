import 'package:core/presentation/resources/fixed_colors.dart';
import 'package:core/presentation/extensions/theme_colors_extension.dart';
import 'package:core/presentation/utils/theme_utils.dart';
import 'package:flutter/material.dart';

class SignatureTooltipWidget extends StatelessWidget {
  final String message;

  const SignatureTooltipWidget({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: context.colors.text.primary,
        borderRadius: const BorderRadius.all(Radius.circular(10)),
        boxShadow: [
          BoxShadow(
            color: FixedColors.shadow.withValues(alpha: 0.16),
            blurRadius: 24,
          ),
          BoxShadow(
            color: FixedColors.shadow.withValues(alpha: 0.08),
            blurRadius: 2,
          )
        ]
      ),
      child: Text(
        message,
        style: ThemeUtils.textStyleInter600().copyWith(
          color: context.colors.background.paper,
          fontSize: 12,
          height: 20 / 12,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}
