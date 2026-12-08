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
- When Twake Workplace embeds the web app (inside Cozy) and owns the theme, the server lists `appearance.theme` in the `readOnlyProperties` of its settings capability, the same way it does for `language`. The app then applies the server value (`light`, `dark`, `auto` for System) through `appearanceProvider` once the server settings load, and stores it so the next start and the web splash open in it. Settings › Appearance is hidden, and `Settings/set` never sends the read-only key. When the key is writable, the server value is ignored and the device choice stays. Outside Cozy (the standalone web app, Android and iOS), the app ignores the server value and keeps Settings › Appearance even when the key is read-only, but still leaves the key out of `Settings/set`.
- System bars follow the theme through one `AnnotatedRegion` at the app root. On web, `splash/theme.js` reads the stored choice before Flutter loads and sets `color-scheme`, the splash background and `theme-color`. In dark, the splash plays `lottie-tmail-dark.json`: the same animation, with the starting tile and envelope tinted for the dark page instead of near-white. The Twake Workplace wordmark stays hidden until the logo draws its first frame. The Android and iOS launch screens follow the device theme, because the OS draws them before the app reads the stored choice. A device in dark with the app set to Light shows a dark launch screen before the first light frame.
- Email bodies: every body is shown on the dark panel. A body that sets no colour of its own gets light text and primary links. A body that sets colours gets the same colours forced with `!important`, transparent backgrounds and no background images, because author colours are picked for white paper and a white sheet breaks the dark page. Images keep their colours. A body that marks its own colours `!important` would beat the forced ones, so it stays on a light sheet. Each open email has a button to view it in light mode, as its author styled it. Editors get dark styles in their shell only: the HTML that is sent or saved carries no dark colour. Print and EML export stay light.

## Consequences

- Changing a colour in the design means changing a token value, not a widget.
- New widgets must use `context.colors`, and the hard-coded colour test enforces it.
- In dark, an email that sets its own colours loses its accents (coloured badges, highlighted text). The light mode button shows them again.
- In an editor whose content sets colours, text colours the user picks show in the forced light text until the content is sent or viewed in light.
- Syncing a theme the user picks in the app to the server setting `appearance.theme` is left to a later ticket.
- A theme Twake Workplace changes while the app is open applies on the next server settings load, not live.
