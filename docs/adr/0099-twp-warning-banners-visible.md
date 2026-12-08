# 99. TWP Warning Banners — Read-Only Visibility

Date: 2026-07-01
Updated: 2026-12-07

## Status

Proposed

## Reference
Parent: [ADR-0098](0098-twp-warning-banners-and-header-cache-consolidation.md)

## Context

Phase 1 of #4484: users see server-driven warning banners (e.g. "external sender") on the email read view, always shown — no dismiss yet (Phase 2).

Key facts:
- `Email.fromJson`/`toJson` already handle arbitrary `header:X:form[:all]` keys generically — a new repeatable header needs zero changes to `Email` itself.
- `EmailHeaderValue.fromJson` branches on the `:all` suffix, returning `AllHeaderValue(List<EmailHeaderValue>)`; each element is a `TextHeaderValue`.
- First use of `.all()`/`AllHeaderValue` in this codebase — every other individual header is singular. Treat parsing as untested territory.
- This phase introduces the new consolidated `individualHeaders` cache field on `DetailedEmailHiveCache` only — `EmailCache` gets the same field in Phase 3.

## Decision

### Parsing
`model/lib/email/twp_warning.dart`: `TwpWarningLevel` enum, `TwpWarning` model, tolerant parser `TwpWarning.parse(String raw, int index)`, header name constants.
- Unknown/missing level → `info`. Malformed lines degrade to best-effort — never throws.
- Parser always produces a non-empty `code` (default `'unknown'`).
- No deduplication: one banner per header, and a warning's index is its position among the `X-TWP-Message` headers, from 0. The web client (twake-mail-frontend) uses the same index, so a dismissal made in one client hides the banner in the other.
- Banner order = header order (JMAP `:all` keeps the server order).
- `X-Suspicious-DisplayName: true` or `X-Suspicious-Domain: true` (any case), set by the mailet container when the From display name looks like a directory user or names a local domain, adds one `level:warn code:suspicious-sender` warning after the `X-TWP-Message` ones (index = number of `X-TWP-Message` headers), unless one of them already has the code `suspicious-sender`. `EmailExtension.twpMessages` appends it as a raw message, so the cache and the offline path carry it like any header, and re-reading it never adds it twice.
- Prefer a localized message for known `code`s, else the header's trailing text. The code→localized-message registry lives in `lib/main/localizations/`, not `model/`.
- `calendar-sender-mismatch` (any case) names the addresses of `X-Twake-Calendar-Sender-Mismatch: organizer=<a@x>; sender=<b@y>` (tmail-backend#3162). `CalendarSenderMismatch.parse` is tolerant: parameters in any order, case-insensitive names, with or without `<…>`, the first value of a repeated parameter wins, control characters are dropped and an address over 320 characters is cut. The text says organizer and sender, the sender only when the organizer is missing, and a generic sentence when the sender is missing too. The server's own text is never shown for this code. Same texts as the web client (twake-mail-frontend).

### Property wiring
Add `header:X-TWP-Message:asText:all`, `header:X-Suspicious-DisplayName:asText`, `header:X-Suspicious-Domain:asText` and `header:X-Twake-Calendar-Sender-Mismatch:asText` to both `ThreadConstants.propertiesGetEmailContent` and `propertiesGetDetailedEmail` (read view only — not thread list).

### Cache shape
New field, mixed value type — **not** a uniform `List<String>`:
```dart
@HiveField(11) Map<String, dynamic>? individualHeaders
```
A header requested singularly (`asText`, no `:all`) stores its raw `String` value directly. A header requested with the `:all` suffix (currently only `X-TWP-Message`) always stores a `List<String>`, **even when the server returns exactly one value** — the value's Dart runtime type (`String` vs `List<String>`), not its length, is what distinguishes "singular header" from "`:all` header" on read. This mirrors `EmailHeaderValue.fromJson`'s own branching (the `:all` suffix always produces `AllHeaderValue`, regardless of element count) and avoids the read-side bug where a single-warning email would otherwise reconstruct as `TextHeaderValue` instead of `AllHeaderValue`, silently diverging from the network-fetched shape. Avoids new Hive nested-type registration (`dynamic` here is always `String` or `List<String>`, nothing else).
- `DetailedEmailHiveCache`: `@HiveField(11)` (verify free at implementation time).
- `EmailCache`: introduced in Phase 3, not here.
- Old cached emails show no banners until next refresh — correct, not a bug.

### Domain/presentation flow
```
Email.individualHeaders['header:X-TWP-Message:asText:all'] : AllHeaderValue
  → EmailExtension.twpWarnings : List<TwpWarning>  (parsed, suspicious-sender appended)
    → read from the content email by TwpWarningStateBridge → TwpWarningNotifier.setWarnings
    (PresentationEmail carries no warnings: the thread list never parses TWP headers)

Offline content-read path only (not a live source):
  DetailedEmail.twpMessages : List<String>?  (domain layer, raw headers)
    ↔ DetailedEmailHiveCache.individualHeaders[twpMessageHeaderName]
       → re-parsed on read → GetEmailContentFromCacheSuccess.emailCurrent.twpWarnings
```

`X-Twake-Calendar-Sender-Mismatch` takes the same offline path as `DetailedEmail.calendarSenderMismatchHeader`, stored under its own key in `individualHeaders`. `TwpWarningNotifier.setWarnings` receives the parsed addresses with the warnings, so the banner resolves the text without reading the email again.

`GetEmailContentFromCacheSuccess.emailCurrent` is rebuilt in `get_email_content_interactor.dart`'s `_getStoredOpenedEmail`/`_getStoredNewEmail`, which merge specific `DetailedEmail` fields back into `emailCache.individualHeaders` by name (today: `sMimeStatusHeader`, `identityHeader`). Both merge blocks must also merge `detailedEmail.twpMessages` in as an `AllHeaderValue` (unconditionally, even for a single warning — never collapsed to a bare string), or offline/cached opens silently show zero banners even though `DetailedEmailHiveCache` stores the header correctly.

### Riverpod notifier
`TwpWarningNotifier extends Notifier<TwpWarningState>` (`twpWarningNotifierProvider`):
- `TwpWarningState` holds `EmailId? emailId`, `List<TwpWarning> warnings`, and `Set<String> dismissedKeywords`.
- `setWarnings(EmailId emailId, List<TwpWarning> warnings)` replaces both the owning email id and the warning list **in one call** — `emailId` is known at exactly the same point `warnings` is (content-load success), so there is no separate "which email does this state belong to" step. This is what Phase 2's dismiss action reads to know which email to patch, instead of re-deriving it from the controller (see ADR-0100).
- `setKeywords(Map<KeyWordIdentifier, bool>?)` recomputes the dismissed set from TWP-prefixed keyword entries (Phase 2 unions this with a local optimistic set).
- `SingleEmailController` feeds it from two independent inputs, kept separate so a keyword-only update never wipes the warnings:
  - `setWarnings(emailCurrent.id, emailCurrent.twpWarnings)` on content-load success (`GetEmailContentSuccess`/`GetEmailContentFromCacheSuccess`, fetched with `propertiesGetEmailContent`, which carries the TWP header).
  - `setKeywords(currentEmail.keywords)` from the controller's Obx/Worker listener on the open email. `currentEmail` resolves to `emailIdsPresentation[_currentEmailId]` on web/tablet or `selectedEmail` on mobile — the WebSocket-updated object. Its `keywords` are in `propertiesDefault`, so they stay current; the TWP header is not, which is why warnings come from the content load instead.
- The notifier is not fed from `DetailedEmail`/`DetailedEmailHiveCache` directly — those are not live and never update on WebSocket.
- The controller accesses the notifier via a widget-layer bridge (a `ConsumerStatefulWidget` wrapper that watches the controller's Rx open-email/content state and forwards to the notifier via `ref`) — not via a global `ProviderContainer`.

### Banner widget
`TwpWarningBanner`: `ConsumerWidget`, no constructor arguments. `ref.watch(twpWarningNotifierProvider)`. If `state.warnings.isEmpty` → `const SizedBox.shrink()`. Else a `Column` of one banner row per warning (in Phase 2, dismissed ones are hidden based on `state.dismissedKeywords`), colored by level. Inserted in `email_view.dart` after `MailUnsubscribedBanner` block.

### Danger avatar badge
While the open email has a visible `error`-level warning (`TwpWarningState.hasDangerWarning`, dismissed warnings excluded), `TwpDangerAvatar` replaces the sender avatar in the read view header with a red round badge with a warning icon, labelled "Dangerous message" for screen readers. It shows only when the notifier's `emailId` is the email of that header, so a collapsed message of the same thread keeps its avatar. `InformationSenderAndReceiverBuilder` turns it on with `showsTwpDangerBadge`, set by `EmailView` only. Same rule as the web client (twake-mail-frontend).

## Consequences
- Banner fallback/localized text renders as plain `Text` — no HTML injection risk.
- Phase 2 depends on `TwpWarning.index`, `TwpWarningState.emailId`, `TwpWarningNotifier` existing, and this widget existing.
- Phase 3 reuses `DetailedEmailHiveCache.individualHeaders` — whichever phase lands second must not redeclare the field under a different `@HiveField` index.
