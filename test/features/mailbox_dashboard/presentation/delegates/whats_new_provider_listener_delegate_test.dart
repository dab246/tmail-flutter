import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tmail_ui_user/features/mailbox_dashboard/presentation/delegates/whats_new_provider_listener_delegate.dart';
import 'package:tmail_ui_user/features/mailbox_dashboard/presentation/riverpod_widgets/mailbox_dashboard_provider_listener_widget.dart';
import 'package:tmail_ui_user/features/whats_new/domain/repository/release_notes_store.dart';
import 'package:tmail_ui_user/features/whats_new/presentation/providers/release_notes_providers.dart';
import 'package:tmail_ui_user/features/whats_new/presentation/widgets/whats_new_dialog.dart';
import 'package:tmail_ui_user/main/localizations/app_localizations_delegate.dart';
import 'package:tmail_ui_user/main/localizations/localization_service.dart';

import '../../../../fixtures/image_fixtures.dart';

class _FakeReleaseNotesStore implements ReleaseNotesStore {
  String? unseenNotes;
  final Uint8List? banner;
  final List<String> askedLanguageCodes = [];
  int markSeenCount = 0;

  _FakeReleaseNotesStore(this.unseenNotes, {this.banner});

  @override
  Future<Uint8List?> readBanner() async => banner;

  @override
  Future<String?> readUnseen(String languageCode) async {
    askedLanguageCodes.add(languageCode);
    return unseenNotes;
  }

  @override
  Future<void> markSeen() async {
    markSeenCount++;
    unseenNotes = null;
  }
}

class _PendingReleaseNotesStore implements ReleaseNotesStore {
  final Completer<String?> pendingNotes = Completer();
  int markSeenCount = 0;

  @override
  Future<String?> readUnseen(String languageCode) => pendingNotes.future;

  @override
  Future<Uint8List?> readBanner() async => null;

  @override
  Future<void> markSeen() async => markSeenCount++;
}

const notes = '- Faster search';
const mailboxText = 'Mailbox';


Future<void> pumpHost(
  WidgetTester tester,
  ReleaseNotesStore store, {
  Locale locale = LocalizationService.defaultLocale,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [releaseNotesStoreProvider.overrideWithValue(store)],
      child: MaterialApp(
        localizationsDelegates: const [
          AppLocalizationsDelegate(),
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: LocalizationService.supportedLocales,
        locale: locale,
        home: const Scaffold(
          body: MailboxDashboardProviderListenerWidget(
            delegateFactories: [WhatsNewProviderListenerDelegate.new],
            child: Text(mailboxText),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void _lifecycleTests() {
  testWidgets('should show the unseen notes over the mailbox', (tester) async {
    await pumpHost(tester, _FakeReleaseNotesStore(notes));

    expect(find.byType(WhatsNewDialog), findsOneWidget);
    expect(find.text('Faster search'), findsOneWidget);
    expect(find.text(mailboxText), findsOneWidget);
  });

  testWidgets('should show the illustration of the build above the notes', (tester) async {
    await pumpHost(tester, _FakeReleaseNotesStore(notes, banner: ImageFixtures.onePixelPng));

    expect(find.byKey(WhatsNewDialog.bannerKey), findsOneWidget);
  });

  testWidgets('should ask the notes in the app language', (tester) async {
    final store = _FakeReleaseNotesStore(notes);

    await pumpHost(tester, store, locale: const Locale('fr', 'FR'));

    expect(store.askedLanguageCodes, ['fr']);
  });

  testWidgets('should not show a dialog when there are no unseen notes', (tester) async {
    final store = _FakeReleaseNotesStore(null);

    await pumpHost(tester, store);

    expect(find.byType(WhatsNewDialog), findsNothing);
    expect(store.markSeenCount, 0);
  });

  testWidgets('should not mark the notes as seen while the dialog is open', (tester) async {
    final store = _FakeReleaseNotesStore(notes);

    await pumpHost(tester, store);

    expect(store.markSeenCount, 0);
  });

  testWidgets('should close the dialog and mark the notes as seen once when Got it is tapped', (tester) async {
    final store = _FakeReleaseNotesStore(notes);
    await pumpHost(tester, store);

    await tester.tap(find.byKey(WhatsNewDialog.gotItKey));
    await tester.pumpAndSettle();

    expect(find.byType(WhatsNewDialog), findsNothing);
    expect(store.markSeenCount, 1);
  });

  testWidgets('should mark the notes as seen when the dialog is dismissed outside', (tester) async {
    final store = _FakeReleaseNotesStore(notes);
    await pumpHost(tester, store);

    await tester.tapAt(const Offset(4, 4));
    await tester.pumpAndSettle();

    expect(find.byType(WhatsNewDialog), findsNothing);
    expect(store.markSeenCount, 1);
  });

  testWidgets('should not show the notes when the dashboard is gone before they are read', (tester) async {
    final store = _PendingReleaseNotesStore();
    await pumpHost(tester, store);

    await tester.pumpWidget(const SizedBox.shrink());
    store.pendingNotes.complete(notes);
    await tester.pumpAndSettle();

    expect(find.byType(WhatsNewDialog), findsNothing);
    expect(store.markSeenCount, 0);
  });
}

void _releaseNotesLinkTests() {
  testWidgets('should show the release notes link when RELEASE_NOTES_URL is a web URL', (tester) async {
    dotenv.testLoad(mergeWith: {'RELEASE_NOTES_URL': 'https://example.com/releases'});

    await pumpHost(tester, _FakeReleaseNotesStore(notes));

    expect(find.byKey(WhatsNewDialog.releaseNotesLinkKey), findsOneWidget);
  });

  testWidgets('should not show the release notes link when RELEASE_NOTES_URL is not a web URL', (tester) async {
    dotenv.testLoad(mergeWith: {'RELEASE_NOTES_URL': 'javascript:alert(1)'});

    await pumpHost(tester, _FakeReleaseNotesStore(notes));

    expect(find.byKey(WhatsNewDialog.releaseNotesLinkKey), findsNothing);
  });
}

void main() {
  setUp(() => dotenv.testLoad(mergeWith: {'RELEASE_NOTES_URL': ''}));

  group('lifecycle', _lifecycleTests);
  group('release notes link', _releaseNotesLinkTests);
}
