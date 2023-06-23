import { Controller } from '@hotwired/stimulus';

export default class extends Controller {
  static targets = ["container"]

  close(event){
    if (this.containerTarget.classList.contains('hidden')) { return }
    // get the first element with the class remote-modal
    const modal = this.containerTarget.querySelector('.remote-modal');
    if (!modal.contains(event.target)) {
      document.body.style.position = '';
      document.body.style.top = '';
      document.body.style.height = '';
      document.body.style.overflowY = '';
      document.body.classList.remove('active-modal');
      this.containerTarget.classList.add('hidden');
      modal.classList.add('hidden');
    }
  }
}
