const closeModal = () => {
  document.getElementById("training-callback-modal").classList.add('hidden');
}

document.addEventListener("turbolinks:load", () => {
  document.getElementById("training-callback-close").addEventListener("click", closeModal)
  document.addEventListener("keyup", (event) => {
    if(!document.getElementById("training-callback-modal").classList.contains("hidden") && event.keyCode === 27 && event.isComposing === false) closeModal();
  })
  document.getElementById("training-callback-open").addEventListener("click", () => {
    document.getElementById("training-callback-modal").classList.remove('hidden');
  })
});
