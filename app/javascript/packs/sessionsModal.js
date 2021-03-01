document.addEventListener("turbolinks:load", () => {
  const closeModal = () => {
    document.getElementById("select-session-modal").classList.add('hidden');
    body.classList.remove('modal-open')
  }

  document.getElementById("select-session-close").addEventListener("click", closeModal)
  document.addEventListener("keyup", (event) => {
    if(!document.getElementById("select-session-modal").classList.contains("hidden") && event.keyCode === 27 && event.isComposing === false) closeModal();
  })
  const elements = Array.from(document.getElementsByClassName("select-session-open"));
  elements.forEach((element) => {
    element.addEventListener("click", () => {
      document.getElementById("select-session-modal").classList.remove('hidden');
      body = document.getElementsByTagName('body')[0];
      body.classList.add('modal-open')
    })
  })
});
