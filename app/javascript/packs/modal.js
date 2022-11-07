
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

const spinnerTemplate = () => {
  return `<div class="absolute h-screen bottom-0 right-0 left-0 top-0 bg-black opacity-75 flex items-center justify-center" style="z-index: 100;" id="body-filter">\
    <i class="fas fa-spinner fa-spin text-6xl text-white font-bold" style="z-index: 150;"></i>\
  </div>\
  `
}

const errorModalTemplate = () => {
  return `<div class="modal relative px-4 w-full max-w-2xl h-full md:h-auto">
        <div class="relative bg-white rounded-lg shadow dark:bg-gray-700">
          <div class="w-full">
            <div class="flex justify-between items-start p-5 rounded-t">
              <div class="w-full-0">
                <h3 class="text-lg font-semibold text-gray-900 dark:text-white">
                  An error occured, please try again later
                </h3>
              </div>
              <i class="close-modal fas fa-times text-lg close-modal cursor-pointer"></i>
            </div>
          </div>
        </div>
      </div>`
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

export { openModal, closeModal, errorModalTemplate, spinnerTemplate };
