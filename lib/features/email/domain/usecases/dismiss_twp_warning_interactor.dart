import 'package:jmap_dart_client/jmap/account_id.dart';
import 'package:jmap_dart_client/jmap/core/session/session.dart';
import 'package:jmap_dart_client/jmap/mail/email/email.dart';
import 'package:model/email/twp_warning.dart';
import 'package:tmail_ui_user/features/email/domain/repository/email_repository.dart';

class DismissTwpWarningInteractor {
  final EmailRepository emailRepository;

  DismissTwpWarningInteractor(this.emailRepository);

  Future<void> execute(
    Session session,
    AccountId accountId,
    EmailId emailId,
    TwpWarning warning,
  ) => emailRepository.dismissTwpWarning(
    session,
    accountId,
    emailId,
    warning,
  );
}
