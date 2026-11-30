/* Ratewarma — helpers de UI (íconos + interacción de previews). Sin dependencias. */
(function () {
  var ICONS = {"ranking": "<path d=\"M3.5 20.5h17M5.5 20.5v-6h4v6M9.5 20.5V8.5h5v12M14.5 20.5v-8h4v8\"/><path d=\"M12 3.5v2\"/>", "map": "<path d=\"M12 21s-7-6.1-7-11.2A7 7 0 0 1 19 9.8C19 14.9 12 21 12 21z\"/><circle cx=\"12\" cy=\"10\" r=\"2.5\"/>", "plus": "<path d=\"M12 5v14M5 12h14\"/>", "wishlist": "<path d=\"M6.5 3.5h11v17l-5.5-3.8-5.5 3.8z\"/>", "journal": "<rect x=\"5\" y=\"3.5\" width=\"14\" height=\"17\" rx=\"2\"/><path d=\"M9 8h6M9 12h6M9 16h3\"/>", "place": "<path d=\"M3.5 20.5h17M5 20.5V10l7-5.5 7 5.5v10.5\"/><path d=\"M10 20.5v-5h4v5\"/>", "service": "<circle cx=\"12\" cy=\"8\" r=\"3.5\"/><path d=\"M5 20.5a7 7 0 0 1 14 0\"/>", "price": "<circle cx=\"12\" cy=\"12\" r=\"8.5\"/><path d=\"M14.5 9.2c-.5-.8-1.4-1.2-2.5-1.2-1.5 0-2.5.8-2.5 2s1 1.7 2.5 2 2.5.8 2.5 2-1 2-2.5 2c-1.1 0-2-.4-2.5-1.2M12 6.5V8M12 16v1.5\"/>", "search": "<circle cx=\"11\" cy=\"11\" r=\"6.5\"/><path d=\"m16 16 4.5 4.5\"/>", "check": "<path d=\"m5 12.5 4.5 4.5L19 7.5\"/>", "route": "<path d=\"M3.5 11 20.5 3.5 13 20.5l-2-7.5z\"/>", "back": "<path d=\"M15 5l-7 7 7 7\"/>", "more": "<circle cx=\"5.5\" cy=\"12\" r=\".8\"/><circle cx=\"12\" cy=\"12\" r=\".8\"/><circle cx=\"18.5\" cy=\"12\" r=\".8\"/>", "filter": "<path d=\"M4 6.5h16M7 12h10M10 17.5h4\"/>", "edit": "<path d=\"M4 20h4L19 9l-4-4L4 16z\"/><path d=\"m13.5 6.5 4 4\"/>", "calendar": "<rect x=\"4\" y=\"5\" width=\"16\" height=\"15\" rx=\"2\"/><path d=\"M4 10h16M8.5 3v4M15.5 3v4\"/>", "crown": "<path d=\"M4 18.5h16M4.5 15.5l-1-9 5 4 3.5-6 3.5 6 5-4-1 9z\"/>", "flame": "<path class=\"fill\" d=\"M12 21.5c-3.9 0-6.5-2.7-6.5-6.3 0-3.3 2.3-5.3 3.7-8.2.3 1.6 1 2.7 2 3.3.3-3 1.6-5.6 4-7.8-.2 2.8.9 4.6 2.2 6.4 1 1.4 1.6 3 1.6 4.8 0 4.4-3.1 7.8-7 7.8z\"/><path class=\"crease\" d=\"M12 18.6c-1.4 0-2.4-1-2.4-2.3 0-1.4 1.2-2.2 2.1-3.7.9 1.4 2.7 2.2 2.7 3.8 0 1.3-1 2.2-2.4 2.2z\"/>", "wrap": "<path d=\"M5.5 8 12 21.5 18.5 8\"/><path d=\"M5.5 8c0-2.8 2.9-4.5 6.5-4.5s6.5 1.7 6.5 4.5c-1.8 1-4 1.5-6.5 1.5S7.3 9 5.5 8z\"/><path d=\"M7.4 12.2c3 1 6.2 1 9.2 0\"/>", "meat": "<path d=\"M12 2.5v3M12 19v2.5\"/><path d=\"M6.5 5.5h11l-3.6 13.5h-3.8z\"/><path d=\"M7.7 10h8.6M9 14.5h6\"/>", "bread": "<path d=\"M3.5 13.5c0-4 3.8-7 8.5-7s8.5 3 8.5 7-3.8 5-8.5 5-8.5-1-8.5-5z\"/><path d=\"M8 11.5c2.5-1.3 5.5-1.3 8 0\"/>", "sauce": "<path d=\"M10.5 2.5h3l.5 3.5h-4z\"/><path d=\"M8.5 9a3 3 0 0 1 3-3h1a3 3 0 0 1 3 3v10a2.5 2.5 0 0 1-2.5 2.5h-2A2.5 2.5 0 0 1 8.5 19z\"/><path d=\"M8.5 13h7\"/>", "fries": "<path d=\"M6.2 11h11.6l-1.7 9.5H7.9z\"/><path d=\"M8.5 11V4.5M11 11V3M13.5 11V4M16 11V5.5\"/>"};
  var MARK = "<defs><mask id=\"{id}\"><rect width=\"64\" height=\"64\" fill=\"#fff\"/><path d=\"M19.5 22.5c8.3 2.3 16.7 2.3 25 0M22 32.5c6.7 1.9 13.3 1.9 20 0M24.4 42.5c5.1 1.4 10.1 1.4 15.2 0\" stroke=\"#000\" stroke-width=\"3.4\" stroke-linecap=\"round\" fill=\"none\"/></mask></defs><path d=\"M32 3.5v7M32 53.5v7\" stroke=\"{fill}\" stroke-width=\"4.5\" stroke-linecap=\"round\"/><path d=\"M17.6 11h28.8c2.3 0 3.9 2.1 3.4 4.3l-8.6 34.8a3 3 0 0 1-2.9 2.3H25.7a3 3 0 0 1-2.9-2.3l-8.6-34.8c-.5-2.2 1.1-4.3 3.4-4.3z\" fill=\"{fill}\" mask=\"url(#{id})\"/>";
  var uid = 0;
  function icon(name) {
    var b = ICONS[name]; if (!b) return '';
    return '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">' + b + '</svg>';
  }
  function mark() {
    var id = 'rwm' + (++uid);
    return '<svg viewBox="0 0 64 64" aria-hidden="true">' + MARK.split('{id}').join(id).split('{fill}').join('currentColor') + '</svg>';
  }
  function band(s) { s = Number(s); return s >= 9 ? 'top' : s >= 7 ? 'good' : s >= 5 ? 'ok' : 'low'; }
  var WORDS = { top: 'De culto', good: 'Vuelvo seguro', ok: 'Zafa', low: 'No vuelvo' };
  function bandWord(s) { return WORDS[band(s)]; }
  function fmt(s) { return String(s).replace('.', ','); }

  function hydrate(root) {
    root = root || document;
    root.querySelectorAll('[data-icon]').forEach(function (el) {
      if (!el.firstChild) { el.classList.add('rw-icon'); el.innerHTML = icon(el.getAttribute('data-icon')); }
    });
    root.querySelectorAll('[data-mark]').forEach(function (el) { if (!el.firstChild) el.innerHTML = mark(); });
    root.querySelectorAll('[data-score]').forEach(function (el) {
      var s = el.getAttribute('data-score'); el.setAttribute('data-band', band(s));
      if (!el.textContent.trim()) el.textContent = fmt(s);
    });
    root.querySelectorAll('[data-band-of]').forEach(function (el) {
      var s = el.getAttribute('data-band-of'); el.setAttribute('data-band', band(s)); el.textContent = bandWord(s);
    });
    // chips: toggle; group with data-single = una sola opción
    root.querySelectorAll('.rw-chip').forEach(function (c) {
      c.addEventListener('click', function () {
        var g = c.closest('[data-single]');
        if (g) g.querySelectorAll('.rw-chip').forEach(function (o) { o.setAttribute('aria-pressed', 'false'); });
        c.setAttribute('aria-pressed', g ? 'true' : String(c.getAttribute('aria-pressed') !== 'true'));
      });
    });
    // picker 1–10
    root.querySelectorAll('.rw-picker').forEach(function (p) {
      var opts = p.querySelectorAll('.rw-picker__opt');
      function set(v) {
        opts.forEach(function (o) { var n = Number(o.textContent); o.setAttribute('aria-pressed', String(n === v)); o.setAttribute('data-filled', String(n < v)); });
        var out = p.querySelector('.rw-picker__value'); if (out) out.textContent = v;
        var w = p.querySelector('[data-band-of]'); if (w) { w.setAttribute('data-band-of', v); w.setAttribute('data-band', band(v)); w.textContent = bandWord(v); }
      }
      opts.forEach(function (o) { o.addEventListener('click', function () { set(Number(o.textContent)); }); });
      var cur = p.querySelector('.rw-picker__opt[aria-pressed="true"]'); if (cur) set(Number(cur.textContent));
    });
    // fueguitos 1–5
    root.querySelectorAll('.rw-flames:not(.rw-flames--read)').forEach(function (g) {
      var beans = g.querySelectorAll('.rw-flame');
      beans.forEach(function (b, i) { b.addEventListener('click', function () { beans.forEach(function (x, j) { x.setAttribute('data-on', String(j <= i)); }); }); });
    });
    // switch (¿algo más?)
    root.querySelectorAll('.rw-switch').forEach(function (s) {
      s.addEventListener('click', function () {
        var on = s.getAttribute('aria-checked') !== 'true'; s.setAttribute('aria-checked', String(on));
        var f = s.closest('.rw-food'); if (f) f.setAttribute('data-open', String(on));
      });
    });
    // pins
    root.querySelectorAll('.rw-pin').forEach(function (pin) {
      pin.addEventListener('click', function () {
        var m = pin.closest('.rw-map'); if (m) m.querySelectorAll('.rw-pin').forEach(function (o) { o.setAttribute('aria-pressed', 'false'); });
        pin.setAttribute('aria-pressed', 'true');
      });
    });
  }
  window.Ratewarma = { icons: ICONS, icon: icon, mark: mark, band: band, bandWord: bandWord, format: fmt, hydrate: hydrate };
})();
