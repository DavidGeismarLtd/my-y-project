import { Controller } from '@hotwired/stimulus';

export default class extends Controller {
  static targets = ['mobileMenu']

  connect() {
    this.isOpen = false
  }

  openMenu() {
    this.isOpen = true
    this.mobileMenuTarget.classList.remove('hidden')
    document.body.style.overflow = 'hidden'
  }

  closeMenu() {
    this.isOpen = false
    this.mobileMenuTarget.classList.add('hidden')
    document.body.style.overflow = ''
  }

  toggle() {
    if (this.isOpen) {
      this.closeMenu()
    } else {
      this.openMenu()
    }
  }
}
