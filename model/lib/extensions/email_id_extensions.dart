import 'package:jmap_dart_client/jmap/core/id.dart';
import 'package:jmap_dart_client/jmap/core/patch_object.dart';
import 'package:jmap_dart_client/jmap/mail/email/email.dart';
import 'package:model/extensions/keyword_identifier_extension.dart';
import 'package:model/email/twp_warning.dart';

extension EmailIdExtension on EmailId {
  String get asString => id.value;

  Map<Id, PatchObject> generateMapUpdateObjectUnsubscribeMail() {
    return {
      id: KeyWordIdentifierExtension.unsubscribeMail.generateUnsubscribeActionPath()
    };
  }

  Map<Id, PatchObject> generateMapUpdateObjectDismissTwpWarning(
    TwpWarning warning,
  ) {
    return {
      id: PatchObject({
        KeyWordIdentifierExtension
            .twpWarningDismissed(warning)
            .generatePath(): true,
      }),
    };
  }
}
