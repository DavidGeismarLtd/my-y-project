import { Controller } from '@hotwired/stimulus';
import { openModal, errorModalTemplate, spinnerTemplate } from 'packs/modal.js';
import axios from 'axios'

export default class extends Controller {
  static targets = ["close"]
  static values = {
    url: String,
    params: Object,
  }

  display(){
    // const modalBackground = document.getElementById('modal-background');
    // modalBackground.classList.remove('hidden');
    const modal = openModal('modal-container');
    modal.insertAdjacentHTML(
      'afterbegin',
      spinnerTemplate()
    );

    axios.post(
      this.urlValue,
      this.paramsValue
    )
    .then(function (response) {
      document.getElementById('body-filter').remove()
      modal.innerHTML = response.data;
    })
    .catch(function (error) {
      document.getElementById('body-filter').remove()
      modal.insertAdjacentHTML(
        'afterbegin',
        errorModalTemplate()
      )
    });
  }
}
