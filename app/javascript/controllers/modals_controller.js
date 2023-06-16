import { Controller } from '@hotwired/stimulus';

export default class extends Controller {
  connect(){
    this.modals = document.getElementsByClassName('open-modal')
    Array.from(this.modals).forEach((element) => {
      const targetId = element.getAttribute('data-target-id');
      element.addEventListener("click", (event) => this.open(targetId, event))
    });
  }

  open(targetId, event) {
    event.preventDefault();
    const modal = document.getElementById(targetId)
    document.body.style.height = '100vh';
    document.body.style.overflowY = 'hidden';
    modal.classList.remove('hidden');
  }
}