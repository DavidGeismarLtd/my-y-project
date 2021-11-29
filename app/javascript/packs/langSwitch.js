document.addEventListener("turbolinks:load", () => {
  document.getElementById('header-lang-switch-button').addEventListener('click', () => {
    document.getElementById('header-lang-switch-dropdown').classList.toggle('hidden')
  })
})
