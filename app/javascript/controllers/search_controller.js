import { Controller } from '@hotwired/stimulus';
export default class extends Controller {
  static targets = ["query"]
  static values = {
    targetId: String
  }

  filter(){
    const searchTerm = this.queryTarget.value.toLowerCase();
    document.querySelectorAll(`#${this.targetIdValue} tbody tr.searchable`).forEach((tr) => {
      if (!tr.textContent.toLowerCase().includes(searchTerm)){
        tr.classList.add('hidden')
      } else {
        tr.classList.remove('hidden')
      }
    })
  }
}
