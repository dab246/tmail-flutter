# 100. TWP Warning Dismiss Persistence

Date: 2026-07-01
Updated: 2026-12-07

## Status

Proposed

## Reference
Parent: [ADR-0098](0098-twp-warning-banners-and-header-cache-consolidation.md); builds on [ADR-0099](0099-twp-warning-banners-visible.md)

## Context

Phase 2 of #4484: dismissing a warning persists across app restarts; shows a red error toast when offline.

Closest existing analogue: the unsubscribe-mail flow (`KeyWordIdentifierExtension.unsubscribeMail` → `EmailIdExtension.generateMapUpdateObjectUnsubscribeMail()` → `EmailApi.unsubscribeMail()` → `SetEmailMethod.addUpdates`).

Key facts:
- `KeyWordIdentifierExtension` has only static, non-parameterized keyword entries today. `twpWarningDismissed(TwpWarning warning)` is the first parameterized `KeyWordIdentifier` factory in this codebase.
- `NetworkConnectionController` is already used by `thread_detail_controller.dart`; this is the first time `SingleEmailController` consumes it.
- No existing keyword supports removal/un-dismiss — every keyword patch is add-only (`true` at `keywords/<value>`).

## Decision

### Keyword
```dart
static KeyWordIdentifier twpWarningDismissed(TwpWarning warning) =>
    KeyWordIdentifier('twp-warning-dismissed-${warning.index}');
```
`TwpWarning.index` is the position of the warning among the `X-TWP-Message` headers (ADR-0099), the key of the original contract (#4484 and its first pull request #4639). The web client (twake-mail-frontend) writes the same keyword, so both clients share one dismissal state on the same account. The headers of a received email never change, so the index of a warning is stable.

### Flow
`TwpWarningBanner` reads `emailId` from `TwpWarningState.emailId` (ADR-0099 — fed into the notifier in the same `setWarnings` call as the warning list, so it's always in sync with what's on screen) rather than reaching into `SingleEmailController` or taking it as a constructor argument.
```
TwpWarningBanner (ConsumerWidget, dismiss tap)
  → emailId = ref.read(twpWarningNotifierProvider).emailId   // fed by setWarnings, ADR-0099
  → SingleEmailController.dismissTwpWarning(emailId, TwpWarning warning)
    → if NOT NetworkConnectionController.isNetworkConnectionAvailable():
         show red error toast — return (banner stays visible, no network call, nothing queued)
    → else:
         DismissTwpWarningInteractor.execute(session, accountId, emailId, warning)
           → EmailRepository.dismissTwpWarning(...)
             → EmailApi: SetEmailMethod(accountId)..addUpdates(
                 {emailId.id: KeyWordIdentifierExtension
                     .twpWarningDismissed(warning).generatePath(): true})
         on success:
           ref.read(twpWarningNotifierProvider.notifier).markDismissed(warning)
           → notifier adds keyword string to its local optimistic set
           → Riverpod state update → ConsumerWidget rebuilds → banner row disappears immediately
           (no email object touched)
         on failure:
           show red error toast (banner stays visible)
```
Live keywords are fed separately: whenever `currentEmail` changes (incl. WebSocket), the controller calls `notifier.setKeywords(currentEmail.keywords)`; effective dismissed set = live ∪ optimistic.

New pieces mirror existing shapes exactly:
- `DismissTwpWarningInteractor` — 4-line shape like `UnsubscribeEmailInteractor`, parameterized by the `TwpWarning` being dismissed.
- `EmailIdExtension.generateMapUpdateObjectDismissTwpWarning(TwpWarning warning)` — mirrors `generateMapUpdateObjectUnsubscribeMail()`.
- Reuses existing `PatchObject`/`SetEmailMethod` machinery — no new JMAP method type.

### Offline semantics
When offline, dismiss shows a red error toast and returns immediately. No local banner hide, no queued mutation, no optimistic update. The banner remains visible until the user is online and successfully dismisses.

### Keyword source and dismiss success → immediate UI update
Live dismissal keywords come from `currentEmail.keywords` (the WebSocket-updated `PresentationEmail`), fed to the notifier via Phase 1's `setKeywords`. The notifier additionally keeps a local optimistic set; its effective dismissed set is the union of the two, so `setKeywords` refreshing the live portion never drops an in-flight dismiss.

On a successful JMAP call, `TwpWarningNotifier.markDismissed(TwpWarning warning)` adds `KeyWordIdentifierExtension.twpWarningDismissed(warning).value` to the local optimistic set. The `TwpWarningBanner` `ConsumerWidget` watches this state and rebuilds immediately — the dismissed banner disappears without waiting for a WebSocket update or email re-fetch. No email object (`DetailedEmail` or `PresentationEmail`) is modified. When the WebSocket update later brings the keyword into `currentEmail`, `setKeywords` folds it into the live set and the union stays consistent.

### Keyword safety
`code` is backend-supplied and not guaranteed to be a safe keyword-path fragment (JMAP keyword paths are `keywords/<value>`; an unsanitized `code` containing `/`, whitespace, or mixed case could produce an invalid patch path or two visually-different codes that collide once lowercased elsewhere). The keyword embeds only the integer index, never `code` or `fallbackText`, so no backend text reaches `KeyWordIdentifier`.

## Consequences
- Dismiss button per-banner, trailing corner, with a11y tooltip (new ARB string).
- Red error toast string for offline and API failure cases (new ARB string).
- Un-dismiss (re-show) is out of scope — no existing keyword in this codebase supports removal.
- `emailId` ownership is resolved by construction: `TwpWarningState.emailId` (ADR-0099) is set in the same call as `warnings`, so the banner and its dismiss action always agree on which email they belong to without a separate lookup.

## Risks

- **Dismissal key stability**: the key is the header position. It holds because a received email's headers never change. The suspicious-sender warning takes the index after the last header, so it also stays put. Two identical headers give two banners, each dismissed on its own, as on the web client.
- **Optimistic/live reconciliation**: the effective dismissed set is `currentEmail.keywords` (live) ∪ local optimistic set. `setKeywords` must union, not replace, so an in-flight dismiss isn't dropped before the WebSocket update lands; the optimistic entry becomes redundant once the live keyword arrives.

## Open questions
- Should un-dismiss be in scope? Assume out of scope unless product says otherwise.
- Confirm exact binding/DI file used for `UnsubscribeEmailInteractor` registration before creating a new one for `DismissTwpWarningInteractor`.
