document.addEventListener("turbolinks:load", () => {
  const sessionSelectables = document.getElementsByClassName('session-selectable')

  Array.from(sessionSelectables).forEach(function(element) {
    element.addEventListener("click", () => {
      element.classList.add("bg-blue-500");
    })
  });
});
