import { Controller } from '@hotwired/stimulus';
export default class extends Controller {
  static targets = ["query"]
  static values = {
    elementsToExpandSelector: String,
    activeElementsSelector: String,
    activeClass: String
  }

  connected(){
    console.log('connected bruv')
  }

  expand(){
    let elementsToExpand = document.querySelectorAll(`${this.elementsToExpandSelectorValue}`)
    let activeElements = document.querySelectorAll(`${this.activeElementsSelectorValue}`)
    activeElements.forEach(el => {
      el.classList.toggle(`${this.activeClassValue}`)
    })
    elementsToExpand.forEach(el => {
      el.classList.toggle("max-h-0");
      el.classList.toggle("max-h-100");
    })
  }
}
