import 'package:core/presentation/views/text/text_field_builder.dart';
import 'package:core/utils/direction_utils.dart';
import 'package:flutter/material.dart';
import 'package:tmail_ui_user/features/composer/presentation/styles/subject_composer_widget_style.dart';
import 'package:tmail_ui_user/main/localizations/app_localizations.dart';

class SubjectComposerWidget extends StatelessWidget {

  final FocusNode? focusNode;
  final TextEditingController textController;
  final ValueChanged<String>? onTextChange;
  final EdgeInsetsGeometry? margin;
  final EdgeInsetsGeometry? padding;

  const SubjectComposerWidget({
    super.key,
    required this.focusNode,
    required this.textController,
    required this.onTextChange,
    this.margin,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: SubjectComposerWidgetStyle.borderColor(context),
            width: 1
          )
        ),
      ),
      margin: margin,
      padding: padding,
      child: TextFieldBuilder(
        cursorColor: SubjectComposerWidgetStyle.cursorColor(context),
        focusNode: focusNode,
        onTextChange: onTextChange,
        maxLines: 1,
        decoration: InputDecoration(
          border: InputBorder.none,
          hintText: AppLocalizations.of(context).subject,
          hintStyle: SubjectComposerWidgetStyle.hintTextStyle(context),
        ),
        textDirection: DirectionUtils.getDirectionByLanguage(context),
        textStyle: SubjectComposerWidgetStyle.inputTextStyle(context),
        controller: textController,
      ),
    );
  }
}