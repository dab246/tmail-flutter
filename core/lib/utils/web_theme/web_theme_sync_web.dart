import 'package:flutter/material.dart';
import 'package:web/web.dart' as web;

Brightness? _syncedBrightness;

/// Keeps what web/splash/theme.js set at load (browser theme color, splash theme) in step with a theme switch at runtime.
void syncWebTheme(Brightness brightness) {
  if (brightness == _syncedBrightness) return;
  _syncedBrightness = brightness;
  final isDark = brightness == Brightness.dark;
  web.document.documentElement?.setAttribute('data-theme', isDark ? 'dark' : 'light');
  // Same values as web/splash/theme.js, whose meta comes first and so wins over the one Flutter adds.
  web.document
      .querySelector('meta[name="theme-color"]')
      ?.setAttribute('content', isDark ? '#2C3039' : '#FFFFFF');
}
