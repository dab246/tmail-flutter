
import 'package:core/presentation/extensions/theme_colors_extension.dart';
import 'package:flutter/material.dart';

class EventAttendeeInformationWidgetStyles {
  static const double maxWidth = 100;
  static const double textSize = 16;
  static Color labelColor(BuildContext context) => context.colors.text.secondary;
  static Color valueColor(BuildContext context) => context.colors.text.primary;
  static Color valueOrganizerColor(BuildContext context) => context.colors.text.secondary;
}