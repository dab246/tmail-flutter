
import 'package:core/presentation/extensions/theme_colors_extension.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';

mixin AppLoaderMixin {

  Widget get loadingWidget {
    return Builder(builder: (context) => Center(child: SizedBox(
        width: 24,
        height: 24,
        child: CupertinoActivityIndicator(color: context.colors.primary.main))));
  }

  Widget get horizontalLoadingWidget {
    return Builder(builder: (context) => Center(
        child: LinearProgressIndicator(
          color: context.colors.primary.main,
          minHeight: 3,
          backgroundColor: context.colors.action.selected)));
  }

  Widget horizontalPercentLoadingWidget(double percent) {
    return Builder(builder: (context) => Center(
        child: LinearPercentIndicator(
          lineHeight: 3.0,
          percent: percent > 1.0 ? 1.0 : percent,
          barRadius: const Radius.circular(4),
          backgroundColor: context.colors.action.selected,
          progressColor: context.colors.primary.main,
        )));
  }
}