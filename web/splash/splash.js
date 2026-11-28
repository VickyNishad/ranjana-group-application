// Branded loading screen (see index.html): fades out once Flutter has drawn
// its first frame. A safety timeout removes it if the app never starts, so
// the page's static fallback content becomes visible instead.
(function () {
  var splash = document.getElementById('splash');
  if (!splash) return;
  var done = false;
  function hide() {
    if (done) return;
    done = true;
    splash.classList.add('splash-hide');
    setTimeout(function () {
      if (splash.parentNode) splash.parentNode.removeChild(splash);
    }, 350);
  }
  window.addEventListener('flutter-first-frame', hide, { once: true });
  setTimeout(hide, 30000);
})();
