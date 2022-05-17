document.addEventListener("DOMContentLoaded", function (event) {

  const toggleAssociatedSessions = document.getElementsByClassName('toggle-associated-sessions')
  Array.from(toggleAssociatedSessions).forEach(toggle => {
    toggle.addEventListener('click', () => {
      toggle.querySelectorAll('.sessions-caret')[0].classList.toggle('fa-rotate-90');
      let sessionsTr = document.getElementById(`sessions-for-program-${toggle.dataset.programId}`)

      let sessionsWrapper = sessionsTr.querySelectorAll('.sessions-wrapper')[0]
      sessionsWrapper.classList.toggle("max-h-0");
      sessionsWrapper.classList.toggle("max-h-100");
    })
  })
})
