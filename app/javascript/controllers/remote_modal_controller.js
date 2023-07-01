import { Controller } from '@hotwired/stimulus';
import { openModal, spinnerTemplate } from 'packs/modal.js';

export default class extends Controller {

  spinner(){
    this.modal = openModal('modal-container');
    this.modal.insertAdjacentHTML(
      'afterbegin',
      spinnerTemplate()
    );
  }
  
  display(event){
    const [data, status, xhr] = event.detail;
    document.getElementById('body-filter').remove()
    this.modal.innerHTML =  xhr.response;
  }
}
