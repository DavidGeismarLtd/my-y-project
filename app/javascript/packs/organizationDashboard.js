document.addEventListener("DOMContentLoaded", function (event) {

  // dashboard sessions
  const toggleAssociatedSessions = document.getElementsByClassName('toggle-associated-sessions')
  Array.from(toggleAssociatedSessions).forEach(toggle => {
    toggle.addEventListener('click', () => {
      toggle.querySelectorAll('.sessions-caret')[0].classList.toggle('fa-rotate-90');
      let sessionsTrDashboard = document.getElementById(`sessions-for-program-${toggle.dataset.programId}`)

      let sessionsWrapper = sessionsTrDashboard.querySelectorAll('.sessions-wrapper')[0]
      sessionsWrapper.classList.toggle("max-h-0");
      sessionsWrapper.classList.toggle("max-h-100");
    })
  })

  // modal sessions
document.querySelector('body').addEventListener('click', function(event) {
  const target = event.target
  if (target.classList.contains('sessions-caret')) {
    target.classList.toggle('fa-rotate-90');
    let sessionsTrModal = document.getElementById(`sessions-for-program-${target.dataset.programId}-modal`)

    let sessionsWrapper = sessionsTrModal.querySelectorAll('.sessions-wrapper')[0]
    sessionsWrapper.classList.toggle("max-h-0");
    sessionsWrapper.classList.toggle("max-h-100");
  }
});

  const toggleAssociatedSessionsModal = document.getElementsByClassName('toggle-associated-sessions-modal')
  Array.from(toggleAssociatedSessionsModal).forEach(toggle => {
    toggle.addEventListener('click', () => {
      toggle.querySelectorAll('.sessions-caret')[0].classList.toggle('fa-rotate-90');
      let sessionsTrModal = document.getElementById(`sessions-for-program-${toggle.dataset.programId}-modal`)

      let sessionsWrapper = sessionsTrModal.querySelectorAll('.sessions-wrapper')[0]
      sessionsWrapper.classList.toggle("max-h-0");
      sessionsWrapper.classList.toggle("max-h-100");
    })
  })
})
