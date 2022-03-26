document.addEventListener("DOMContentLoaded", () => {
  const body = document.body;
  // get elements with class modal-open
  // those elements must implement data-target-id
  const modalOpenElements = document.getElementsByClassName('open-modal')
  // alert('hoo')
  const openModal = (element) => {
    event.preventDefault();
    const targetId = element.getAttribute('data-target-id');
    const modal = document.getElementById(targetId)
    body.style.height = '100vh';
    body.style.overflowY = 'hidden';
    body.classList.add('active-modal');
    modal.classList.remove('hidden');
  }
  Array.from(modalOpenElements).forEach(function(element) {
    element.addEventListener("click", () => openModal(element))
  });

  const closeModal = (element) => {
    body.style.position = '';
    body.style.top = '';
    body.style.height = '';
    body.style.overflowY = '';
    body.classList.remove('active-modal');
    element.closest('.modal').classList.add('hidden');
  }
  const modalCloseElements = document.getElementsByClassName('close-modal')
  // document.addEventListener("keyup", (event) => {
  //   if(!previewModal.classList.contains("hidden") && event.keyCode === 27 && event.isComposing === false) closeModal();
  // })
  Array.from(modalCloseElements).forEach(function(element) {
    element.addEventListener("click", () => closeModal(element))
  });
})
