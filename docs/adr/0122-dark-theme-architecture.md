# 122. Dark theme architecture

Date: 2026-12-04

## Status

Proposed

## Context

- Users ask for a dark theme (#1713), switchable from the settings. The app had a single white `ThemeData`, about 1950 hard-coded colours (`AppColor.*`, `Colors.*`, `Color(0x…)`) and SVG icons with baked-in fills.
- The design system ships light and dark colour tokens (`TwakeUiColors extends ThemeExtension`), matching twake-mui, so the web and mobile apps share one palette.
- Email bodies are third-party HTML: some set their own colours, most do not.

## Decision

- Colours come only from `TwakeUiColors`, read through `context.colors`. Widgets never hold a hex, `Colors.*` or `AppColor.*` value. A repository test fails on a hard-coded colour outside the token and palette files. Colours that do not follow the theme (label colours chosen by the user, avatar gradients, file type icons) live in a palette file with a dark variant where contrast needs one.
- `ThemeUtils.buildAppTheme(brightness)` builds the light and dark `ThemeData` from the tokens. `GetMaterialApp` gets `theme`, `darkTheme` and `themeMode`.
- The choice (Light, Dark, System, default System) is an `AppearanceConfig` in local preferences (SharedPreferences), per device and readable before sign in. `appearanceProvider` (Riverpod) reads it synchronously, so the first frame already has the right theme. Settings › Appearance changes it through `UpdateLocalSettingsInteractor` and it applies at once.
- System bars follow the theme through one `AnnotatedRegion` at the app root. On web, `splash/theme.js` reads the stored choice before Flutter loads and sets `color-scheme`, the splash background and `theme-color`.
- Email bodies: a body that sets no colour of its own is shown with light text on the dark panel. A body that sets colours keeps a white sheet. Each open email has a button to view it in light mode. Editors get dark styles in their shell only: the HTML that is sent or saved carries no dark colour. Print and EML export stay light.

## Consequences

- Changing a colour in the design means changing a token value, not a widget.
- New widgets must use `context.colors`, and the hard-coded colour test enforces it.
- Syncing the choice with the server setting `appearance.theme` is left to a later ticket.
