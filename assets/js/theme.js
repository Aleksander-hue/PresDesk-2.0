(function () {
  'use strict';
  var KEY = 'pressdesk.theme';
  var root = document.documentElement;
  function systemTheme() {
    return window.matchMedia && window.matchMedia('(prefers-color-scheme: dark)').matches ? 'dark' : 'light';
  }
  function applyTheme(theme, persist) {
    theme = theme === 'dark' ? 'dark' : 'light';
    root.setAttribute('data-theme', theme);
    var meta = document.querySelector('meta[name="theme-color"]');
    if (meta) meta.setAttribute('content', theme === 'dark' ? '#111315' : '#F6F5F2');
    document.querySelectorAll('[data-theme-toggle]').forEach(function (button) {
      button.textContent = theme === 'dark' ? '☀' : '☾';
      button.setAttribute('aria-label', theme === 'dark' ? 'Włącz jasny motyw' : 'Włącz ciemny motyw');
      button.setAttribute('title', theme === 'dark' ? 'Jasny motyw' : 'Ciemny motyw');
      button.setAttribute('aria-pressed', theme === 'dark' ? 'true' : 'false');
    });
    if (persist) {
      try { localStorage.setItem(KEY, theme); } catch (error) {}
    }
  }
  var saved = '';
  try { saved = localStorage.getItem(KEY) || ''; } catch (error) {}
  applyTheme(saved === 'dark' || saved === 'light' ? saved : systemTheme(), false);
  document.addEventListener('click', function (event) {
    var button = event.target.closest('[data-theme-toggle]');
    if (!button) return;
    applyTheme(root.getAttribute('data-theme') === 'dark' ? 'light' : 'dark', true);
  });
  if (window.matchMedia) {
    var preference = window.matchMedia('(prefers-color-scheme: dark)');
    if (preference.addEventListener) preference.addEventListener('change', function () {
      var choice = '';
      try { choice = localStorage.getItem(KEY) || ''; } catch (error) {}
      if (!choice) applyTheme(systemTheme(), false);
    });
  }
})();