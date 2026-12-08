
import 'package:core/core.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_svg/svg.dart';
import 'package:model/model.dart';

class EmailActionCupertinoActionSheetActionBuilder extends CupertinoActionSheetActionBuilder<PresentationEmail> {

  final PresentationEmail presentationEmail;
  final SvgPicture? actionSelected;
  final Color? bgColor;
  final EdgeInsetsGeometry? iconLeftPadding;
  final EdgeInsetsGeometry? iconRightPadding;

  EmailActionCupertinoActionSheetActionBuilder(
      Key key,
      SvgPicture actionIcon,
      String actionName,
      this.presentationEmail,
      {
        this.actionSelected,
        this.bgColor,
        this.iconLeftPadding,
        this.iconRightPadding,
      }
  ) : super(key, actionIcon, actionName);

  @override
  Widget build() {
    return Builder(builder: (context) => Container(
      color: bgColor ?? context.colors.background.paper,
      child: MouseRegion(
        cursor: PlatformInfo.isWeb ? WidgetStateMouseCursor.clickable : MouseCursor.defer,
        child: CupertinoActionSheetAction(
          key: key,
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Padding(
                padding: iconLeftPadding ?? const EdgeInsets.only(left: 12, right: 16),
                child: actionIcon),
            Expanded(child: Text(actionName, textAlign: TextAlign.left, style: actionTextStyle(context))),
          ]),
          onPressed: () {
            if (onCupertinoActionSheetActionClick != null) {
              onCupertinoActionSheetActionClick!(presentationEmail);
            }
          },
        ),
      ),
    ));
  }
}