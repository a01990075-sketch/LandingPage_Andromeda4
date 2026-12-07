(function () {
  'use strict';
  var pad = function (n) { return String(n).padStart(2, '0'); };
  var $ = function (id) { return document.getElementById(id); };

  $('year').textContent = new Date().getFullYear();

  // ---- Fondo de estrellas ----
  var c = $('stars'), ctx = c.getContext('2d'), stars = [];
  var reduce = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
  function resize() {
    c.width = innerWidth; c.height = innerHeight;
    var n = Math.round(c.width * c.height / 9000);
    stars = [];
    for (var i = 0; i < n; i++) {
      stars.push({ x: Math.random() * c.width, y: Math.random() * c.height, r: Math.random() * 1.4 + .3, p: Math.random() * 6.28, v: Math.random() * .02 + .005, cy: Math.random() < .12 });
    }
  }
  function draw() {
    ctx.clearRect(0, 0, c.width, c.height);
    stars.forEach(function (s) {
      s.p += s.v;
      var a = reduce ? .6 : .35 + .55 * Math.abs(Math.sin(s.p));
      ctx.globalAlpha = a;
      ctx.fillStyle = s.cy ? '#00EFE7' : '#ffffff';
      ctx.beginPath(); ctx.arc(s.x, s.y, s.r, 0, 6.28); ctx.fill();
    });
    if (!reduce) requestAnimationFrame(draw);
  }
  addEventListener('resize', resize);
  resize(); draw();
})();
