const closePopin = () => {
  document.getElementById("training-callback-popin").classList.add('hidden');
}

document.addEventListener("turbolinks:load", (event) => {
  document.getElementById("training-callback-close").addEventListener("click", closePopin)

  document.addEventListener("keyup", (event) => {
    if(!document.getElementById("training-callback-popin").classList.contains("hidden") && event.keyCode === 27 && event.isComposing === false) closePopin();
  })
  document.getElementById("training-callback-open").addEventListener("click", (event) => {
    document.getElementById("training-callback-popin").classList.remove('hidden');
  })
});
