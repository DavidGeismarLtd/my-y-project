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

var stopVideo = function ( ) {
	var iframe = document.getElementById( '#video-preview-iframe');
	if ( iframe ) {
    iframe[0].contentWindow.postMessage('{"event":"command","func":"' + 'stopVideo' + '","args":""}', '*');
	}
};

document.addEventListener("turbolinks:load", () => {
  const closeModal = () => {
    stopVideo();
    document.getElementById("video-preview-modal").classList.add('hidden');
  }
  document.getElementById("video-preview-modal-close").addEventListener("click", closeModal)
  document.addEventListener("keyup", (event) => {
    if(!document.getElementById("video-preview-modal").classList.contains("hidden") && event.keyCode === 27 && event.isComposing === false) closeModal();
  })
  const elements = document.getElementsByClassName("video-preview-modal-open")
  Array.from(elements).forEach(function(element) {
    element.addEventListener("click", () => {
      const previewUrl = element.getAttribute('data-preview-url');
      document.getElementById('video-preview-iframe').src = previewUrl
      document.getElementById("video-preview-modal").classList.remove('hidden');
    })
  });
});
