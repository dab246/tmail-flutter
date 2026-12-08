
import 'package:core/presentation/extensions/theme_colors_extension.dart';
import 'package:core/presentation/resources/image_paths.dart';
import 'package:flutter/material.dart';
import 'package:tmail_ui_user/main/localizations/app_localizations.dart';

enum SendingState {
  waiting,
  running,
  error,
  canceled,
  success;

  String getTitle(BuildContext context) {
    switch(this) {
      case SendingState.waiting:
      case SendingState.running:
      case SendingState.success:
        return AppLocalizations.of(context).pending;
      case SendingState.canceled:
        return AppLocalizations.of(context).canceled;
      case SendingState.error:
        return AppLocalizations.of(context).error;
    }
  }

  String getIcon(ImagePaths imagePaths) {
    switch(this) {
      case SendingState.waiting:
      case SendingState.running:
      case SendingState.success:
      case SendingState.canceled:
        return imagePaths.icDelivering;
      case SendingState.error:
        return imagePaths.icError;
    }
  }

  String getAvatarGroup(ImagePaths imagePaths) {
    switch(this) {
      case SendingState.running:
        return imagePaths.icAvatarGroupDelivering;
      case SendingState.waiting:
      case SendingState.error:
      case SendingState.success:
      case SendingState.canceled:
        return imagePaths.icAvatarGroup;
    }
  }

  String getAvatarPersonal(ImagePaths imagePaths) {
    switch(this) {
      case SendingState.running:
        return imagePaths.icAvatarPersonalDelivering;
      case SendingState.waiting:
      case SendingState.error:
      case SendingState.success:
      case SendingState.canceled:
        return imagePaths.icAvatarPersonal;
    }
  }

  Color getTitleColor(BuildContext context) {
    switch(this) {
      case SendingState.waiting:
      case SendingState.running:
      case SendingState.success:
      case SendingState.canceled:
        return context.colors.text.primary;
      case SendingState.error:
        return context.colors.error.main;
    }
  }

  Color getBackgroundColor(BuildContext context) {
    switch(this) {
      case SendingState.waiting:
      case SendingState.running:
      case SendingState.success:
      case SendingState.canceled:
        return context.colors.background.defaultColor;
      case SendingState.error:
        return context.colors.error.main.withValues(alpha: 0.08);
    }
  }

  Color getTitleSendingEmailItemColor(BuildContext context) {
    switch(this) {
      case SendingState.running:
        return context.colors.text.secondary;
      case SendingState.waiting:
      case SendingState.error:
      case SendingState.success:
      case SendingState.canceled:
        return context.colors.text.primary;
    }
  }

  Color getSubTitleSendingEmailItemColor(BuildContext context) {
    switch(this) {
      case SendingState.running:
        return context.colors.text.secondary;
      case SendingState.waiting:
      case SendingState.error:
      case SendingState.success:
      case SendingState.canceled:
        return context.colors.text.primary;
    }
  }
}