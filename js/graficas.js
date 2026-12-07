(function () {
  'use strict';
  var btns = document.querySelectorAll('.seg button');
  var imgs = document.querySelectorAll('img[data-g]');
  if (!btns.length) return;
  btns.forEach(function (b) {
    b.addEventListener('click', function () {
      var set = b.getAttribute('data-set');
      btns.forEach(function (x) {
        var on = x === b;
        x.classList.toggle('on', on);
        x.setAttribute('aria-pressed', on ? 'true' : 'false');
      });
      imgs.forEach(function (im) {
        im.src = 'assets/grafica-' + im.getAttribute('data-g') + '-' + set + '.png';
      });
    });
  });
})();
