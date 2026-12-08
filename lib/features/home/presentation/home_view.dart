import 'package:core/presentation/extensions/theme_colors_extension.dart';
import 'package:core/utils/platform_info.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:lottie_native/lottie_native.dart';
import 'package:tmail_ui_user/features/home/presentation/home_controller.dart';

class HomeView extends GetWidget<HomeController> {
  const HomeView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Same colour as the native and web splash, so the hand-off shows no flash.
    final background = context.isDarkTheme
        ? context.colors.background.defaultColor
        : context.colors.background.paper;

    if (PlatformInfo.isIOS) {
      return ColoredBox(
        color: background,
        child: Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: 176,
              height: 176,
              child: LottieView.fromAsset(
                filePath: context.isDarkTheme
                    ? controller.imagePaths.animLottieTmailDark
                    : controller.imagePaths.animLottieTmail,
                loop: false,
              ),
            ),
            Positioned(
              bottom: 40,
              child: SafeArea(
                child: Image.asset(
                  context.isDarkTheme
                      ? controller.imagePaths.icTwakeWorkplaceDark
                      : controller.imagePaths.icTwakeWorkplace,
                  width: 210,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      color: background,
      child: const SizedBox(
        width: 100,
        height: 100,
        child: CupertinoActivityIndicator(),
      ),
    );
  }
}