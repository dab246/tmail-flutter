
import 'package:core/presentation/extensions/theme_colors_extension.dart';
import 'package:flutter/material.dart';

class InsertImageLoadingIndicator extends StatelessWidget {

  final bool isInserting;

  const InsertImageLoadingIndicator({
    super.key,
    required this.isInserting
  });

  @override
  Widget build(BuildContext context) {
    if (isInserting) {
     return Align(
       alignment: Alignment.center,
       child: CircularProgressIndicator(
         color: context.colors.primary.main
       )
     );
    } else {
      return const SizedBox.shrink();
    }
  }
}
