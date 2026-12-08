// Runs right after the splash player is parsed, before its module upgrades it.
(function () {
  var root = document.documentElement;
  var player = document.querySelector('dotlottie-player');
  var revealed = false;
  function reveal() {
    if (revealed) return;
    revealed = true;
    root.setAttribute('data-splash-ready', '');
  }
  if (!player) {
    reveal();
    return;
  }
  // Same animation, but the logo grows from a tile tinted for the dark page instead of a near-white one.
  if (root.getAttribute('data-theme') === 'dark') {
    player.setAttribute('src', '/splash/lottie-tmail-dark.json');
  }
  player.addEventListener('frame', reveal);
  player.addEventListener('data_fail', reveal);
  player.addEventListener('error', reveal);
  // A player that never loads must not keep the branding hidden.
  setTimeout(reveal, 3000);
})();
