document.addEventListener("DOMContentLoaded", () => {
  const businessAdminEnrollButtons = document.querySelectorAll('.enroll-collaborator')
  const enrollModal = document.getElementById('enroll-collaborator-modal')
  Array.from(businessAdminEnrollButtons).forEach((button) => {
    button.addEventListener('click', () => {
      document.getElementById('session-dates').classList.add('hidden')
      document.getElementById('enroll-collaborator-modal-product-image').src = button.dataset.productImageUrl
      document.getElementById('enroll-collaborator-modal-product-title').textContent = button.dataset.productTitle
      if (button.dataset.sessionStartDate) {
        document.getElementById('session-dates').classList.remove('hidden')
        document.getElementById('enroll-collaborator-modal-session-start-date').textContent = button.dataset.sessionStartDate
        document.getElementById('enroll-collaborator-modal-session-end-date').textContent = button.dataset.sessionEndDate
      }
      document.getElementById('register_collaborators_learning_item_global_id').value = button.dataset.learningItemGlobalId
      document.getElementById('register_collaborators_product_id').value = button.dataset.productId
    })
  })
})
