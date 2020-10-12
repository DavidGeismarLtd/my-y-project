document.addEventListener("turbolinks:load", () => {
  const closeModal = () => {
    document.getElementById("program-callback-modal").classList.add('hidden');
  }

  document.getElementById("program-callback-close").addEventListener("click", closeModal)
  document.addEventListener("keyup", (event) => {
    if(!document.getElementById("program-callback-modal").classList.contains("hidden") && event.keyCode === 27 && event.isComposing === false) closeModal();
  })
  document.getElementById("program-callback-open").addEventListener("click", () => {
    document.getElementById("program-callback-modal").classList.remove('hidden');
  })
});
