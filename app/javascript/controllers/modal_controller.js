import { Controller } from '@hotwired/stimulus';

export default class extends Controller {
  static targets = ["close", "modalContainer", "modal"]
  static values = { targetId: String}

  closeOutside(event){
    if (!this.modalContainerTarget.contains(event.target)) {
      this.close();
    }
  }

  close() {
    document.body.style.position = '';
    document.body.style.top = '';
    document.body.style.height = '';
    document.body.style.overflowY = '';
    this.modalTarget.classList.add('hidden');
  }
}