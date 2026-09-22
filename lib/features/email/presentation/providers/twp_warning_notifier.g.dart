// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'twp_warning_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(TwpWarningNotifier)
final twpWarningNotifierProvider = TwpWarningNotifierProvider._();

final class TwpWarningNotifierProvider
    extends $NotifierProvider<TwpWarningNotifier, TwpWarningState> {
  TwpWarningNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'twpWarningNotifierProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$twpWarningNotifierHash();

  @$internal
  @override
  TwpWarningNotifier create() => TwpWarningNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TwpWarningState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TwpWarningState>(value),
    );
  }
}

String _$twpWarningNotifierHash() =>
    r'1961fec0327965807e0e8c71dfff9e5968eae26b';

abstract class _$TwpWarningNotifier extends $Notifier<TwpWarningState> {
  TwpWarningState build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<TwpWarningState, TwpWarningState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<TwpWarningState, TwpWarningState>,
              TwpWarningState,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
