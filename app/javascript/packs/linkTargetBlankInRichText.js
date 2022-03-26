document.addEventListener("DOMContentLoaded", function() {
  document.querySelectorAll('.richtext a').forEach(function(link) {
    if (link.host !== window.location.host) {
      link.target = "_blank"
    }
  })
})
