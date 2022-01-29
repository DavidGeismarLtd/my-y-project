window.addEventListener('scroll', function() {
  let buyMeMobileBanner = document.getElementById("buy-me-mobile")
  if (buyMeMobileBanner) {
    var y = window.scrollY;
    if (y > 700) {
      document.getElementById("buy-me-mobile").classList.remove("show-on-scroll");
    } else {
      document.getElementById("buy-me-mobile").classList.add('show-on-scroll');
    }
  }
});
