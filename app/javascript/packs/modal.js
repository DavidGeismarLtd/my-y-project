
const openModal = (targetId, event) => {
  if (event) {
    event.preventDefault();
  }
  const modal = document.getElementById(targetId)
  document.body.style.height = '100vh';
  document.body.style.overflowY = 'hidden';
  document.body.classList.add('active-modal');
  modal.classList.remove('hidden');
  return modal
}

const closeModal = (element) => {
  document.body.style.position = '';
  document.body.style.top = '';
  document.body.style.height = '';
  document.body.style.overflowY = '';
  document.body.classList.remove('active-modal');
  const modalBackground = document.getElementById('modal-background');
  const modalContainer = document.getElementById('modal-container')
  modalBackground.classList.add('hidden');
  modalContainer.classList.add('hidden');
  element.closest('.modal').classList.add('hidden');
}

document.addEventListener("DOMContentLoaded", () => {

  // get elements with class modal-open
  // those elements must implement data-target-id
  const modalOpenElements = document.getElementsByClassName('open-modal')
  // alert('hoo')
  Array.from(modalOpenElements).forEach(function(element) {
    const targetId = element.getAttribute('data-target-id');
    element.addEventListener("click", (event) => openModal(targetId, event))
  });

  const modalCloseElements = document.getElementsByClassName('close-modal')

  Array.from(modalCloseElements).forEach(function(element) {
    element.addEventListener("click", (event) => closeModal(event.target))
  });

  document.body.addEventListener('click', () => {
    if (event.target.classList.contains('close-modal')){
      closeModal(event.target)
    }
  })
})

export { openModal, closeModal };
