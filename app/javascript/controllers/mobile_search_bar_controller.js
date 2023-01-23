import { Controller } from '@hotwired/stimulus';
export default class extends Controller {
  static targets = ['input', 'container', 'backdrop']

  connect(){
    document.addEventListener("click", (event) => {
      if (!this.inputTarget.contains(event.target) && !this.containerTarget.classList.contains('hidden') && this.backdropTarget.contains(event.target)) {

        this.containerTarget.classList.add('hidden')
      }
    });
  }
}