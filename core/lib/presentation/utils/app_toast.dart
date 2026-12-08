import 'package:core/presentation/extensions/theme_colors_extension.dart';
import 'package:core/presentation/extensions/color_extension.dart';
import 'package:core/presentation/resources/image_paths.dart';
import 'package:core/presentation/utils/responsive_utils.dart';
import 'package:core/presentation/utils/theme_utils.dart';
import 'package:core/presentation/views/toast/tmail_toast.dart';
import 'package:core/presentation/views/toast/toast_position.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:pointer_interceptor/pointer_interceptor.dart';

class AppToast {

  void showToastErrorMessage(
    BuildContext context,
    String message,
    {
      Color? leadingSVGIconColor,
      String? leadingSVGIcon,
      Duration? duration,
    }
  ) {
    final imagePaths = Get.find<ImagePaths>();
    showToastMessage(
      context,
      message,
      backgroundColor: context.toastColors.error.main,
      textColor: context.toastColors.error.contrastText,
      leadingSVGIconColor: leadingSVGIconColor ?? (leadingSVGIcon == null ? context.toastColors.error.contrastText : null),
      leadingSVGIcon: leadingSVGIcon ?? imagePaths.icNotConnection,
      duration: duration
    );
  }

  void showToastSuccessMessage(
    BuildContext context,
    String message,
    {
      Color? leadingSVGIconColor,
      String? leadingSVGIcon,
      Duration? duration,
    }
  ) {
    final imagePaths = Get.find<ImagePaths>();
    showToastMessage(
      context,
      message,
      backgroundColor: context.toastColors.success.main,
      textColor: context.toastColors.success.contrastText,
      leadingSVGIconColor: leadingSVGIconColor ?? (leadingSVGIcon == null ? context.toastColors.success.contrastText : null),
      leadingSVGIcon: leadingSVGIcon ?? imagePaths.icToastSuccessMessage,
      duration: duration
    );
  }

  void showToastWarningMessage(
    BuildContext context,
    String message,
    {
      Color? leadingSVGIconColor,
      String? leadingSVGIcon,
      Duration? duration,
    }
  ) {
    final imagePaths = Get.find<ImagePaths>();
    showToastMessage(
      context,
      message,
      backgroundColor: context.toastColors.warning.main,
      textColor: context.toastColors.warning.contrastText,
      leadingSVGIconColor: leadingSVGIconColor ?? (leadingSVGIcon == null ? context.toastColors.warning.contrastText : null),
      leadingSVGIcon: leadingSVGIcon ?? imagePaths.icInfoCircleOutline,
      duration: duration
    );
  }

  void showToastMessage(
    BuildContext context,
    String message,
    {
      String? actionName,
      Function? onActionClick,
      Widget? actionIcon,
      Widget? leadingIcon,
      String? leadingSVGIcon,
      Color? leadingSVGIconColor,
      double? maxWidth,
      bool infinityToast = false,
      Color? backgroundColor,
      Color? textColor,
      Color? textActionColor,
      TextStyle? textStyle,
      EdgeInsets? padding,
      TextAlign? textAlign,
      Duration? duration,
    }
  ) {
    final responsiveUtils = Get.find<ResponsiveUtils>();
    Widget? trailingWidget;
    if (actionName != null) {
      if (actionIcon == null) {
        trailingWidget = PointerInterceptor(
          child: TextButton(
            onPressed: () {
              ToastView.dismiss();
              onActionClick?.call();
            },
            child: Text(
              actionName,
              style: ThemeUtils.defaultTextStyleInterFont.copyWith(
                fontSize: 15,
                fontWeight: FontWeight.normal,
                color: textActionColor ?? context.toastColors.primary.contrastText
              ),
            ),
          ),
        );
      } else {
        trailingWidget = PointerInterceptor(
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () {
                ToastView.dismiss();
                onActionClick?.call();
              },
              customBorder: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ColorFiltered(
                      colorFilter: (textActionColor ?? context.toastColors.primary.contrastText).asFilter()!,
                      child: actionIcon,
                    ),
                    Text(
                      actionName,
                      style: ThemeUtils.defaultTextStyleInterFont.copyWith(
                        fontSize: 15,
                        fontWeight: FontWeight.normal,
                        color: textActionColor ?? context.toastColors.primary.contrastText
                      ),
                    )
                  ]
                ),
              )
            ),
          ),
        );
      }
    }

    Widget? leadingWidget;
    if (leadingIcon != null) {
      leadingWidget = PointerInterceptor(child: leadingIcon);
    } else {
      if (leadingSVGIcon != null) {
        leadingWidget = PointerInterceptor(
          child: SvgPicture.asset(
            leadingSVGIcon,
            width: 24,
            height: 24,
            fit: BoxFit.fill,
            colorFilter: leadingSVGIconColor?.asFilter(),
          )
        );
      }
    }

    TMailToast.showToast(
      message,
      context,
      maxWidth: maxWidth ?? responsiveUtils.getMaxWidthToast(context),
      toastPosition: ToastPosition.BOTTOM,
      textStyle: textStyle ?? ThemeUtils.defaultTextStyleInterFont.copyWith(
        fontSize: 15,
        fontWeight: FontWeight.normal,
        color: textColor ?? context.colors.primary.main
      ),
      backgroundColor: backgroundColor ?? context.colors.background.paper,
      trailing: trailingWidget,
      leading: leadingWidget,
      padding: padding,
      textAlign: textAlign,
      toastDuration: infinityToast
        ? null
        : (duration ?? const Duration(seconds: 3)),
    );
  }

  void showToastMessageWithMultipleActions(
    BuildContext context,
    String message,
    {
      List<({
        String? actionName,
        Function? onActionClick,
        Widget? actionIcon
      })> actions = const [],
      Widget? leadingIcon,
      String? leadingSVGIcon,
      Color? leadingSVGIconColor,
      double? maxWidth,
      bool infinityToast = false,
      Color? backgroundColor,
      Color? textColor,
      Color? textActionColor,
      TextStyle? textStyle,
      EdgeInsets? padding,
      TextAlign? textAlign,
      Duration? duration,
    }
  ) {
    final responsiveUtils = Get.find<ResponsiveUtils>();
    List<Widget> trailingWidgets = [];
    for (var action in actions) {
      if (action.actionName == null) continue;

      if (action.actionIcon == null) {
        trailingWidgets.add(PointerInterceptor(
          child: TextButton(
            onPressed: () {
              ToastView.dismiss();
              action.onActionClick?.call();
            },
            child: Text(
              action.actionName!,
              style: ThemeUtils.defaultTextStyleInterFont.copyWith(
                fontSize: 15,
                fontWeight: FontWeight.normal,
                color: textActionColor ?? context.toastColors.primary.contrastText
              ),
            ),
          ),
        ));
      } else {
        trailingWidgets.add(PointerInterceptor(
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () {
                ToastView.dismiss();
                action.onActionClick?.call();
              },
              customBorder: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(5),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ColorFiltered(
                      colorFilter: (textActionColor ?? context.toastColors.primary.contrastText).asFilter()!,
                      child: action.actionIcon!,
                    ),
                    Text(
                      action.actionName!,
                      style: ThemeUtils.defaultTextStyleInterFont.copyWith(
                        fontSize: 15,
                        fontWeight: FontWeight.normal,
                        color: textActionColor ?? context.toastColors.primary.contrastText
                      ),
                    )
                  ],
                ),
              ),
            ),
          ),
        ));
      }
    }

    Widget? leadingWidget;
    if (leadingIcon != null) {
      leadingWidget = PointerInterceptor(child: leadingIcon);
    } else {
      if (leadingSVGIcon != null) {
        leadingWidget = PointerInterceptor(
          child: SvgPicture.asset(
            leadingSVGIcon,
            width: 24,
            height: 24,
            fit: BoxFit.fill,
            colorFilter: leadingSVGIconColor?.asFilter(),
          )
        );
      }
    }

    TMailToast.showToast(
      message,
      context,
      maxWidth: maxWidth ?? responsiveUtils.getMaxWidthToast(context),
      toastPosition: ToastPosition.BOTTOM,
      textStyle: textStyle ?? ThemeUtils.defaultTextStyleInterFont.copyWith(
        fontSize: 15,
        fontWeight: FontWeight.normal,
        color: textColor ?? context.colors.primary.main
      ),
      backgroundColor: backgroundColor ?? context.colors.background.paper,
      trailing: Row(children: trailingWidgets),
      leading: leadingWidget,
      padding: padding,
      textAlign: textAlign,
      toastDuration: infinityToast
        ? null
        : (duration ?? const Duration(seconds: 3)),
    );
  }
}
