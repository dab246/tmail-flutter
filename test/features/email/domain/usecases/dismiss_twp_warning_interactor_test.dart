import 'package:flutter_test/flutter_test.dart';
import 'package:jmap_dart_client/jmap/core/id.dart';
import 'package:jmap_dart_client/jmap/mail/email/email.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:model/email/twp_warning.dart';
import 'package:tmail_ui_user/features/email/domain/repository/email_repository.dart';
import 'package:tmail_ui_user/features/email/domain/usecases/dismiss_twp_warning_interactor.dart';

import '../../../../fixtures/account_fixtures.dart';
import '../../../../fixtures/session_fixtures.dart';
import 'dismiss_twp_warning_interactor_test.mocks.dart';

@GenerateNiceMocks([MockSpec<EmailRepository>()])
void main() {
  late MockEmailRepository repository;
  late DismissTwpWarningInteractor interactor;

  setUp(() {
    repository = MockEmailRepository();
    interactor = DismissTwpWarningInteractor(repository);
  });

  test('forwards session, account, email, and warning to repository', () async {
    final emailId = EmailId(Id('email-id'));
    final warning = TwpWarning.parse('level:error code:virus Virus', 0);
    when(repository.dismissTwpWarning(any, any, any, any))
        .thenAnswer((_) async {});

    await interactor.execute(
      SessionFixtures.aliceSession,
      AccountFixtures.aliceAccountId,
      emailId,
      warning,
    );

    verify(repository.dismissTwpWarning(
      SessionFixtures.aliceSession,
      AccountFixtures.aliceAccountId,
      emailId,
      warning,
    )).called(1);
  });

  test('preserves repository failures for the presentation owner', () async {
    final failure = StateError('failed');
    when(repository.dismissTwpWarning(any, any, any, any)).thenThrow(failure);

    expect(
      () => interactor.execute(
        SessionFixtures.aliceSession,
        AccountFixtures.aliceAccountId,
        EmailId(Id('email-id')),
        TwpWarning.parse('Warning', 0),
      ),
      throwsA(same(failure)),
    );
  });
}
