document.addEventListener("DOMContentLoaded", () => {
  const businessAdminEnrollButtons = document.querySelectorAll('.enroll-collaborator-to-learning-items')
  const enrollModal = document.getElementById('enroll-collaborator-to-learning-items-modal')
  Array.from(businessAdminEnrollButtons).forEach((button) => {
    button.addEventListener('click', () => {
      document.getElementById('enroll-collaborator-to-learning-items-modal-image').src = button.dataset.collaboratorImageUrl
      document.getElementById('enroll-collaborator-to-learning-items-modal-title').textContent = button.dataset.collaboratorTitle
      document.getElementById('enroll-collaborator-to-learning-items-modal-full-name').textContent = button.dataset.collaboratorFullName
      document.getElementById('enroll-collaborator-to-learning-items-modal-email').textContent = button.dataset.collaboratorEmail
    })
  })
})
