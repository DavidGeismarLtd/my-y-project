document.addEventListener('turbolinks:before-visit', () => {
  window['referrer'] = window.location.href
})
