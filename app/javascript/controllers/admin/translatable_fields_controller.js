import { Controller } from '@hotwired/stimulus';
export default class extends Controller {
  static targets = [ "field" ]

  showFields(event){
    this.fieldTargets.forEach(element => {
      if (element.dataset.lang == event.target.dataset.lang) {
        element.classList.remove('hidden')
      } else {
        if (!element.classList.contains('hidden')) {
          element.classList.add('hidden')
        }
      }
    });
  }
}
