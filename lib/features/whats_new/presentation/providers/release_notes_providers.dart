import 'package:flutter/services.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:tmail_ui_user/features/manage_account/presentation/providers/local/local_cache_managers_providers.dart';
import 'package:tmail_ui_user/features/whats_new/data/repository/release_notes_store_impl.dart';
import 'package:tmail_ui_user/features/whats_new/domain/repository/release_notes_store.dart';

part 'release_notes_providers.g.dart';

@riverpod
ReleaseNotesStore releaseNotesStore(Ref ref) =>
    ReleaseNotesStoreImpl(rootBundle, ref.watch(sharedPreferencesProvider));
