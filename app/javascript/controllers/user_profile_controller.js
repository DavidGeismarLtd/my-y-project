import { Controller } from '@hotwired/stimulus';
export default class extends Controller {
  static targets = ['main', 'form', 'editbtn', 'cancelbtn']

  show() {
    this.formTarget.classList.add('!-mt-0')
    this.editbtnTarget.classList.add('!hidden')
    this.cancelbtnTarget.classList.remove('!hidden')
    this.mainTarget.classList.add('rounded-bl-none')
    this.mainTarget.classList.add('rounded-br-none')
  }

  hide() {
    this.formTarget.classList.remove('!-mt-0')
    this.editbtnTarget.classList.remove('!hidden')
    this.cancelbtnTarget.classList.add('!hidden')
    this.mainTarget.classList.remove('rounded-bl-none')
    this.mainTarget.classList.remove('rounded-br-none')
  }
}