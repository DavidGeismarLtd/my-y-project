document.addEventListener("DOMContentLoaded", () => {
  const videoIframe = document.getElementById('video-preview-iframe')

  const elements = document.getElementsByClassName("video-preview-modal-open")
  Array.from(elements).forEach(function(element) {
    element.addEventListener("click", () => {
      const previewUrl = element.getAttribute('data-preview-url');
      videoIframe.src = previewUrl
    })
  });
});
