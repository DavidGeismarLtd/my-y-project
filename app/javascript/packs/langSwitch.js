document.addEventListener("DOMContentLoaded", () => {
  // desktop
  if (document.getElementById('header-lang-switch-button')) {
    document.getElementById('header-lang-switch-button').addEventListener('click', () => {
      document.getElementById('header-lang-switch-dropdown').classList.toggle('hidden')
    })
  }
})
