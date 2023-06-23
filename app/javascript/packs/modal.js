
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

export { openModal, errorModalTemplate, spinnerTemplate };
