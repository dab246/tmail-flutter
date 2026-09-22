@TestOn('vm')

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:jmap_dart_client/jmap/core/id.dart';
import 'package:jmap_dart_client/jmap/mail/email/email.dart';
import 'package:jmap_dart_client/jmap/mail/email/email_header_value.dart';
import 'package:jmap_dart_client/jmap/mail/email/individual_header_identifier.dart';
import 'package:model/email/twp_warning.dart';
import 'package:tmail_ui_user/features/caching/clients/email_cache_client.dart';
import 'package:tmail_ui_user/features/caching/config/hive_cache_config.dart';
import 'package:tmail_ui_user/features/thread/data/extensions/email_cache_extension.dart';
import 'package:tmail_ui_user/features/thread/data/extensions/email_extension.dart';

import '../../fixtures/email_fixtures.dart';

void main() {

  late EmailCacheClient emailCacheClient;

  setUpAll(() async {
    await HiveCacheConfig.instance.setUp(cachePath: Directory.current.path);
  });

  setUp(() {
    emailCacheClient = EmailCacheClient();
  });

  group('[delete]', () {
    test('cache should delete item successfully when cache empty', () async {
      await emailCacheClient.deleteItem(EmailFixtures.email1.id.toString());

      final remainingItems = await emailCacheClient.getAll();

      expect(remainingItems.length, equals(0));
    });

    test('cache should not delete item which not in the list', () async {
      await emailCacheClient.insertItem(
          EmailFixtures.email1.id.toString(),
          EmailFixtures.email1.toEmailCache());

      await emailCacheClient.insertItem(
          EmailFixtures.email2.id.toString(),
          EmailFixtures.email2.toEmailCache());

      await emailCacheClient.deleteItem(EmailFixtures.email3.id.toString());

      final remainingItems = await emailCacheClient.getAll();

      expect(remainingItems.length, equals(2));
      expect(
        remainingItems,
        containsAll({
          EmailFixtures.email1.toEmailCache(),
          EmailFixtures.email2.toEmailCache()
        }));
    });

    test('cache should delete item successfully', () async {
      await emailCacheClient.insertItem(
        EmailFixtures.email1.id.toString(),
        EmailFixtures.email1.toEmailCache());

      await emailCacheClient.insertItem(
        EmailFixtures.email2.id.toString(),
        EmailFixtures.email2.toEmailCache());

      await emailCacheClient.deleteItem(EmailFixtures.email1.id.toString());

      final remainingItems = await emailCacheClient.getAll();

      expect(remainingItems.length, equals(1));
      expect(remainingItems.first, equals(EmailFixtures.email2.toEmailCache()));
    });

    test('cache should not delete item twice', () async {
      await emailCacheClient.insertItem(
          EmailFixtures.email1.id.toString(),
          EmailFixtures.email1.toEmailCache());

      await emailCacheClient.insertItem(
          EmailFixtures.email2.id.toString(),
          EmailFixtures.email2.toEmailCache());

      await emailCacheClient.deleteItem(EmailFixtures.email1.id.toString());
      await emailCacheClient.deleteItem(EmailFixtures.email1.id.toString());

      final remainingItems = await emailCacheClient.getAll();

      expect(remainingItems.length, equals(1));
      expect(remainingItems.first, equals(EmailFixtures.email2.toEmailCache()));
    });
  });

  group('[add]', () {
    test('cache should add item when cache empty', () async {
      await emailCacheClient.insertItem(
          EmailFixtures.email1.id.toString(),
          EmailFixtures.email1.toEmailCache());

      final remainingItems = await emailCacheClient.getAll();

      expect(remainingItems.length, equals(1));
      expect(remainingItems.first, equals(EmailFixtures.email1.toEmailCache()));
    });

    test('cache should add item when cache not empty', () async {
      await emailCacheClient.insertItem(
          EmailFixtures.email1.id.toString(),
          EmailFixtures.email1.toEmailCache());

      await emailCacheClient.insertItem(
          EmailFixtures.email2.id.toString(),
          EmailFixtures.email2.toEmailCache());

      final remainingItems = await emailCacheClient.getAll();

      expect(remainingItems.length, equals(2));
      expect(
        remainingItems,
        containsAll({
          EmailFixtures.email1.toEmailCache(),
          EmailFixtures.email2.toEmailCache()
        }));
    });

    test('cache should preserve consolidated individual-header types', () async {
      final twpHeaderId = IndividualHeaderIdentifier
          .asText(twpMessageHeaderName)
          .all();
      final email = Email(
        id: EmailId(Id('individual-headers')),
        individualHeaders: {
          IndividualHeaderIdentifier.headerMdn:
              const TextHeaderValue('mdn@example.com'),
          twpHeaderId: const AllHeaderValue([
            TextHeaderValue('single warning'),
          ]),
        },
      );
      await emailCacheClient.insertItem(
        email.id.toString(),
        email.toEmailCache(),
      );

      final restored = (await emailCacheClient.getAll()).single.toEmail();

      expect(restored.headerMdn?.value, 'mdn@example.com');
      expect(restored.individualHeaders[twpHeaderId], isA<AllHeaderValue>());
      expect(
        (restored.individualHeaders[twpHeaderId] as AllHeaderValue).values,
        const [TextHeaderValue('single warning')],
      );
    });

    test('cache should not add item twice', () async {
      await emailCacheClient.insertItem(
          EmailFixtures.email1.id.toString(),
          EmailFixtures.email1.toEmailCache());

      await emailCacheClient.insertItem(
          EmailFixtures.email1.id.toString(),
          EmailFixtures.email1.toEmailCache());

      final remainingItems = await emailCacheClient.getAll();

      expect(remainingItems.length, equals(1));
      expect(
        remainingItems,
        containsAll({
          EmailFixtures.email1.toEmailCache(),
        }));
    });
  });

  group('[update]', () {
    test('cache should update item when update to iem which not in cache', () async {
      await emailCacheClient.updateItem(
          EmailFixtures.email1.id.toString(),
          EmailFixtures.email1.toEmailCache());

      final remainingItems = await emailCacheClient.getAll();

      expect(remainingItems.length, equals(1));
      expect(remainingItems.first, equals(EmailFixtures.email1.toEmailCache()));
    });

    test('cache should update correctly item', () async {
      await emailCacheClient.insertItem(
          EmailFixtures.email1.id.toString(),
          EmailFixtures.email1.toEmailCache());

      await emailCacheClient.insertItem(
          EmailFixtures.email2.id.toString(),
          EmailFixtures.email2.toEmailCache());

      await emailCacheClient.updateItem(
          EmailFixtures.email1.id.toString(),
          EmailFixtures.email3.toEmailCache());

      final remainingItems = await emailCacheClient.getAll();

      expect(remainingItems.length, equals(2));
      expect(
        remainingItems,
        containsAll({
          EmailFixtures.email2.toEmailCache(),
          EmailFixtures.email3.toEmailCache()
        }));
    });
  });

  tearDown(() async {
    await emailCacheClient.deleteBox();
  });
}
