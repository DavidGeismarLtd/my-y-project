import { Controller } from '@hotwired/stimulus'

export default class extends Controller {
  static targets = ["radio"]

  connect() {
    console.log("loaded")
  }

  select(event) {

    if (event.target.closest('[data-action*="accordion#toggle"]')) {
      return
    }

    const radio = this.radioTarget.querySelector('input[type="radio"]')
    
    radio.checked = true
  }
}