function fadeOutEffect(fadeTarget) {
  fadeTarget.classList.remove("opacity-100")
  fadeTarget.classList.add("opacity-0")
}

function setCookiePreferences(cookiePref) {
  // Create cookie for the banner
  let d = new Date();
  d.setTime(d.getTime() + (365 * 24 * 60 * 60 * 1000));
  let expires = `expires=${d.toUTCString()};`
  document.cookie = `_yunoo-cookie-preferences=${cookiePref};${expires};path=/;`
}

document.addEventListener("DOMContentLoaded", function() {
  const cookieBanner = document.getElementById('cookie-banner')

  function setCookiePrefAndCloseBanner(cookiePref) {
    setCookiePreferences(cookiePref)
    fadeOutEffect(cookieBanner)
  }

  if (cookieBanner) {
    document.getElementById('no-cookie').addEventListener('click', function(){
      setCookiePrefAndCloseBanner('necessary')
    })
    document.getElementById('cookie-know-more-btn').addEventListener('click', function() {
      document.getElementById('base-cookie').classList.add('hidden');
      document.getElementById('know-more-cookie').classList.remove("hidden");
    })
    document.getElementById('set-custom-cookies').addEventListener('click', function() {
      let selections = Array.from(document.querySelectorAll("#custom-select-cookies input[type=checkbox]:checked")).map(e => e.value)
      setCookiePrefAndCloseBanner(selections)
    })
    document.getElementById('accept-all-cookies').addEventListener('click', function() {
    setCookiePrefAndCloseBanner('all')
  });
  } 
})
