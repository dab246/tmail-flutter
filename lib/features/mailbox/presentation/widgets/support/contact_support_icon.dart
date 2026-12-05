import 'package:core/presentation/extensions/theme_colors_extension.dart';
import 'package:core/presentation/views/button/tmail_button_widget.dart';
import 'package:flutter/material.dart';

class ContactSupportIcon extends StatelessWidget {

  final String icon;
  final VoidCallback onTapAction;

  const ContactSupportIcon({
    super.key,
    required this.icon,
    required this.onTapAction,
  });

  @override
  Widget build(BuildContext context) {
    return TMailButtonWidget.fromIcon(
      icon: icon,
      backgroundColor: Colors.transparent,
      iconSize: 24,
      iconColor: context.colors.text.secondary,
      padding: const EdgeInsets.all(8),
      onTapActionCallback: onTapAction,
    );
  }
}
