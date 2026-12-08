import 'package:core/presentation/resources/image_paths.dart';
import 'package:core/presentation/state/failure.dart';
import 'package:core/presentation/state/success.dart';
import 'package:core/presentation/utils/responsive_utils.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:model/mailbox/expand_mode.dart';
import 'package:tmail_ui_user/features/base/widget/list_skeleton.dart';
import 'package:tmail_ui_user/features/mailbox/presentation/model/mailbox_categories_expand_mode.dart';
import 'package:tmail_ui_user/features/mailbox/presentation/model/mailbox_node.dart';
import 'package:tmail_ui_user/features/manage_account/presentation/mailbox_visibility/mailbox_visibility_controller.dart';
import 'package:tmail_ui_user/features/manage_account/presentation/mailbox_visibility/mailbox_visibility_view.dart';
import 'package:tmail_ui_user/main/localizations/app_localizations_delegate.dart';
import 'package:tmail_ui_user/main/localizations/localization_service.dart';

import 'mailbox_visibility_view_test.mocks.dart';

@GenerateNiceMocks([
  MockSpec<MailboxVisibilityController>(),
  MockSpec<ResponsiveUtils>(),
])
void main() {
  late MockMailboxVisibilityController controller;
  late Rx<Either<Failure, Success>> viewState;
  late RxBool treeLoaded;

  Future<void> pumpMailboxVisibilityView(WidgetTester tester) async {
    await tester.pumpWidget(GetMaterialApp(
      locale: LocalizationService.defaultLocale,
      supportedLocales: LocalizationService.supportedLocales,
      localizationsDelegates: const [
        AppLocalizationsDelegate(),
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: Scaffold(body: MailboxVisibilityView()),
    ));
    await tester.pump();
  }

  setUp(() {
    Get.testMode = true;
    controller = MockMailboxVisibilityController();
    final responsiveUtils = MockResponsiveUtils();
    viewState = Rx<Either<Failure, Success>>(Right(LoadingState()));
    treeLoaded = false.obs;

    // GetX runs the lifecycle hooks when a controller is registered.
    when(controller.onStart).thenReturn(InternalFinalCallback<void>(callback: () {}));
    when(controller.onDelete).thenReturn(InternalFinalCallback<void>(callback: () {}));
    when(controller.viewState).thenReturn(viewState);
    // The real getters read the mailbox trees, which the Obx around them needs.
    when(controller.defaultMailboxIsNotEmpty).thenAnswer((_) => treeLoaded.value);
    final noFolders = false.obs;
    when(controller.personalMailboxIsNotEmpty).thenAnswer((_) => noFolders.value);
    when(controller.teamMailboxesIsNotEmpty).thenAnswer((_) => noFolders.value);
    when(controller.defaultRootNode).thenReturn(MailboxNode.root());
    when(controller.foldersExpandMode).thenReturn(Rx(ExpandMode.COLLAPSE));
    when(controller.mailboxCategoriesExpandMode).thenReturn(MailboxCategoriesExpandMode.initial().obs);
    when(controller.mailboxListScrollController).thenReturn(ScrollController());
    when(controller.imagePaths).thenReturn(ImagePaths());
    when(controller.responsiveUtils).thenReturn(responsiveUtils);
    Get.put<ResponsiveUtils>(responsiveUtils);
    Get.put<ImagePaths>(ImagePaths());
    Get.put<MailboxVisibilityController>(controller);
  });

  tearDown(Get.reset);

  group('MailboxVisibilityView while loading', () {
    testWidgets('should show the tree skeleton while the folders load for the first time', (tester) async {
      await pumpMailboxVisibilityView(tester);

      expect(find.byType(ListSkeleton), findsOneWidget);
      expect(find.byType(CupertinoActivityIndicator), findsNothing);
    });

    testWidgets('should keep the spinner when folders already on screen reload', (tester) async {
      treeLoaded.value = true;

      await pumpMailboxVisibilityView(tester);

      expect(find.byType(ListSkeleton), findsNothing);
      expect(find.byType(CupertinoActivityIndicator), findsOneWidget);
    });

    testWidgets('should show neither once the folders have loaded', (tester) async {
      viewState.value = Right(UIState.idle);

      await pumpMailboxVisibilityView(tester);

      expect(find.byType(ListSkeleton), findsNothing);
      expect(find.byType(CupertinoActivityIndicator), findsNothing);
    });
  });
}
