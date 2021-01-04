document.addEventListener("turbolinks:load", (event) => {
  let flash = document.getElementById("flash")
  let removeFlash = () => {
    flash.classList.add('hidden');
  }
  if (flash) {
    setTimeout(removeFlash, 5000);
  }
})
