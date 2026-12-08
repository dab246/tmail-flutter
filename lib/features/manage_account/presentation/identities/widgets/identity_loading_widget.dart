import 'package:core/presentation/state/failure.dart';
import 'package:core/presentation/state/success.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:tmail_ui_user/features/manage_account/domain/state/get_all_identities_state.dart';
import 'package:tmail_ui_user/features/base/model/ui_keys.dart';
import 'package:tmail_ui_user/features/base/widget/list_skeleton.dart';

class IdentityLoadingWidget extends StatelessWidget {

  final Either<Failure, Success> identityViewState;

  const IdentityLoadingWidget({
    super.key,
    required this.identityViewState,
  });

  @override
  Widget build(BuildContext context) {
    return identityViewState.fold(
      (failure) => const SizedBox.shrink(),
      (success) {
        if (success is GetAllIdentitiesLoading) {
          return const ListSkeleton(
            key: Key(UiKeys.settingsListSkeleton),
            rowCount: 3,
            rowHeight: 64,
            hasSecondLine: true,
            padding: EdgeInsets.symmetric(horizontal: 16),
          );
        } else {
          return const SizedBox.shrink();
        }
      },
    );
  }
}