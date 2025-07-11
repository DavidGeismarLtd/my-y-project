import { Controller } from '@hotwired/stimulus';
export default class extends Controller {
  static targets = ['submenu']

  toggleMobileMenu() {
    const mobileMenu = document.getElementById("mobile-menu");
    mobileMenu.classList.toggle("closed");
    this.element.classList.toggle("open");
  }

  // Toggle submenu in mobile menu
  toggleSubmenu(event) {
    const button = event.currentTarget
    const arrow = button.querySelector('svg')

    // The submenu is the next sibling of the parent div (button's parent)
    const parentDiv = button.parentElement
    const submenu = parentDiv.nextElementSibling

    if (submenu && submenu.classList.contains('hidden')) {
      // Show submenu
      submenu.classList.remove('hidden')
      arrow.style.transform = 'rotate(180deg)'
    } else if (submenu) {
      // Hide submenu
      submenu.classList.add('hidden')
      arrow.style.transform = 'rotate(0deg)'
    }
  }
}
