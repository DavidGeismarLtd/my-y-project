document.addEventListener("turbolinks:load", () => {
  // desktop
  document.getElementById('header-lang-switch-button').addEventListener('click', () => {
    document.getElementById('header-lang-switch-dropdown').classList.toggle('hidden')
  })
  // mobile
  document.getElementById('mobile-choose-lang-btn').addEventListener('click', () => {
    document.getElementById('mobile-lang-switch-dropdown').classList.toggle('invisible')
  })
})
