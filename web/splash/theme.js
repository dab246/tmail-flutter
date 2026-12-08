// Applies the saved appearance before Flutter starts, so a dark app never loads on a white page.
(function () {
  var mode = 'system';
  try {
    // shared_preferences stores each string JSON-encoded under a "flutter." prefix.
    var stored = window.localStorage.getItem('flutter.PREFERENCES_SETTING_APPEARANCE');
    if (stored) mode = JSON.parse(JSON.parse(stored)).themeMode || mode;
  } catch (e) {
    console.warn('Could not read the saved appearance, following the system', e);
  }
  var isDark = mode === 'dark' ||
    (mode !== 'light' && window.matchMedia && window.matchMedia('(prefers-color-scheme: dark)').matches);
  var root = document.documentElement;
  root.setAttribute('data-theme', isDark ? 'dark' : 'light');
  var themeColor = document.createElement('meta');
  themeColor.name = 'theme-color';
  themeColor.content = isDark ? '#2C3039' : '#FFFFFF';
  document.head.appendChild(themeColor);
})();
