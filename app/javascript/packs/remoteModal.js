import { openModal } from 'packs/modal.js';
import axios from 'axios'

const displayRemoteModal = (event) => {
  const dataset = event.target.dataset;
  const modalBackground = document.getElementById('modal-background');
  modalBackground.classList.remove('hidden');
  const modal = openModal('modal-container');


  modal.insertAdjacentHTML(
    'afterbegin',
    `<div class="absolute h-screen bottom-0 right-0 left-0 top-0 bg-black opacity-75 flex items-center justify-center" style="z-index: 100;" id="body-filter">\
      <i class="fas fa-spinner fa-spin text-6xl text-white font-bold" style="z-index: 150;"></i>\
    </div>\
    `
  );

  axios.post(
    dataset.modalRemoteUrl,
    buildModalParams(dataset)
  )
  .then(function (response) {
    document.getElementById('body-filter').remove()
    modal.innerHTML = response.data;
  })
  .catch(function (error) {
    document.getElementById('body-filter').remove()
    modal.insertAdjacentHTML(
      'afterbegin',
      `<div class="modal relative px-4 w-full max-w-2xl h-full md:h-auto">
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
    )
  });
}

const camelToSnakeCase = str => str.replace(/[A-Z]/g, letter => `_${letter.toLowerCase()}`);

const buildModalParams = (dataset) => {
  let params = {
    locale: document.body.dataset.locale
  }
  // get all elements from dataset that start with modal
  for (const [key, value] of Object.entries(dataset)) {
      if (key.startsWith("modalParam")) {
        let param = key.replace('modalParam', '').replace(/./, c => c.toLowerCase());
        if (param != 'remoteUrl' || param != 'targetId') {
          params[camelToSnakeCase(param)] = value
        }
      }
  }
  return params
}
document.addEventListener("DOMContentLoaded", () => {
  const remoteModals = document.querySelectorAll('[data-modal-remote-url]')
  Array.from(remoteModals).forEach(function(element) {
    element.addEventListener("click", (event) => {
      event.preventDefault();
      displayRemoteModal(event)
    })
  });

})
