document.addEventListener("turbolinks:load", (event) => {
  document.getElementById("close-mobile-menu").addEventListener("click", (event) => {
    document.getElementById("mobile-menu").classList.add('hidden');
  })
  document.getElementById("open-mobile-menu").addEventListener("click", (event) => {
    document.getElementById("mobile-menu").classList.remove('hidden');
  })
});
