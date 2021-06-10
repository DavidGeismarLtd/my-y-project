document.addEventListener("turbolinks:load", () => {
  const previewModal = document.getElementById('video-preview-modal')
  const videoIframe = document.getElementById('video-preview-iframe')
  const closeModal = () => {
    videoIframe.src = ''
    previewModal.classList.add('hidden');
  }

  document.getElementById("video-preview-modal-close").addEventListener("click", closeModal)
  document.addEventListener("keyup", (event) => {
    if(!previewModal.classList.contains("hidden") && event.keyCode === 27 && event.isComposing === false) closeModal();
  })
  const elements = document.getElementsByClassName("video-preview-modal-open")
  Array.from(elements).forEach(function(element) {
    element.addEventListener("click", () => {
      const previewUrl = element.getAttribute('data-preview-url');
      videoIframe.src = previewUrl
      previewModal.classList.remove('hidden');
    })
  });
});
