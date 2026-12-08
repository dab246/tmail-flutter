import 'package:core/presentation/resources/image_paths.dart';
import 'package:core/presentation/state/success.dart';
import 'package:core/presentation/state/failure.dart';
import 'package:core/presentation/utils/responsive_utils.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forward/forward/tmail_forward.dart';
import 'package:get/get.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:jmap_dart_client/jmap/mail/email/email_address.dart';
import 'package:tmail_ui_user/features/base/widget/list_skeleton.dart';
import 'package:tmail_ui_user/features/manage_account/presentation/forward/controller/forward_recipient_controller.dart';
import 'package:tmail_ui_user/features/manage_account/presentation/forward/forward_controller.dart';
import 'package:tmail_ui_user/features/manage_account/presentation/forward/forward_view.dart';
import 'package:tmail_ui_user/features/manage_account/presentation/manage_account_dashboard_controller.dart';
import 'package:tmail_ui_user/features/manage_account/presentation/model/recipient_forward.dart';
import 'package:tmail_ui_user/main/localizations/app_localizations_delegate.dart';
import 'package:tmail_ui_user/main/localizations/localization_service.dart';

import 'forward_view_test.mocks.dart';

@GenerateNiceMocks([
  MockSpec<ForwardController>(),
  MockSpec<ForwardRecipientController>(),
  MockSpec<ManageAccountDashBoardController>(),
  MockSpec<ResponsiveUtils>(),
])
void main() {
  late MockForwardController controller;
  late Rx<Either<Failure, Success>> viewState;
  late Rxn<TMailForward> currentForward;

  Future<void> pumpForwardView(WidgetTester tester) async {
    await tester.pumpWidget(GetMaterialApp(
      locale: LocalizationService.defaultLocale,
      supportedLocales: LocalizationService.supportedLocales,
      localizationsDelegates: const [
        AppLocalizationsDelegate(),
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: Scaffold(body: ForwardView()),
    ));
    await tester.pump();
  }

  setUp(() {
    Get.testMode = true;
    controller = MockForwardController();
    final recipientController = MockForwardRecipientController();
    final responsiveUtils = MockResponsiveUtils();
    viewState = Rx<Either<Failure, Success>>(Right(LoadingState()));
    currentForward = Rxn<TMailForward>();

    // GetX runs the lifecycle hooks when a controller is registered.
    when(controller.onStart).thenReturn(InternalFinalCallback<void>(callback: () {}));
    when(controller.onDelete).thenReturn(InternalFinalCallback<void>(callback: () {}));
    when(controller.viewState).thenReturn(viewState);
    when(controller.currentForward).thenReturn(currentForward);
    when(controller.listRecipientForward).thenReturn(RxList<RecipientForward>());
    // The real getter reads currentForward, which the Obx around it needs.
    when(controller.currentForwardLocalCopyState).thenAnswer((_) => currentForward.value?.localCopy ?? false);
    when(controller.forwardWarningBannerState).thenReturn(Rxn());
    when(controller.imagePaths).thenReturn(ImagePaths());
    when(controller.responsiveUtils).thenReturn(responsiveUtils);
    when(controller.recipientController).thenReturn(recipientController);
    when(controller.accountDashBoardController).thenReturn(MockManageAccountDashBoardController());
    when(recipientController.listRecipients).thenReturn(RxList<EmailAddress>());
    when(recipientController.inputRecipientController).thenReturn(TextEditingController());
    Get.put<ResponsiveUtils>(responsiveUtils);
    Get.put<ImagePaths>(ImagePaths());
    Get.put<ForwardController>(controller);
  });

  tearDown(Get.reset);

  group('ForwardView while loading', () {
    testWidgets('should show the skeleton while the forward loads for the first time', (tester) async {
      await pumpForwardView(tester);

      expect(find.byType(ListSkeleton), findsOneWidget);
      expect(find.byType(CupertinoActivityIndicator), findsNothing);
    });

    testWidgets('should keep the spinner when the first recipient is being added', (tester) async {
      currentForward.value = TMailForward(localCopy: false, forwards: const {});

      await pumpForwardView(tester);

      expect(find.byType(ListSkeleton), findsNothing);
      expect(find.byType(CupertinoActivityIndicator), findsOneWidget);
    });

    testWidgets('should show neither once the forward has loaded', (tester) async {
      currentForward.value = TMailForward(localCopy: false, forwards: const {});
      viewState.value = Right(UIState.idle);

      await pumpForwardView(tester);

      expect(find.byType(ListSkeleton), findsNothing);
      expect(find.byType(CupertinoActivityIndicator), findsNothing);
    });
  });
}
