import { Controller } from '@hotwired/stimulus';

export default class extends Controller {
  static targets = ["close"]

  close(event){
    document.body.style.position = '';
    document.body.style.top = '';
    document.body.style.height = '';
    document.body.style.overflowY = '';
    document.body.classList.remove('active-modal');
    const modalBackground = document.getElementById('modal-background');
    const modalContainer = document.getElementById('modal-container')
    modalBackground.classList.add('hidden');
    modalContainer.classList.add('hidden');
    event.target.closest('.modal').classList.add('hidden');
  }
}
