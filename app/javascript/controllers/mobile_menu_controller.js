import { Controller } from '@hotwired/stimulus';
export default class extends Controller {
  toggleMobileMenu(){
    const mobileMenu = document.getElementById("mobile-menu");
    mobileMenu.classList.toggle("hidden");
    this.element.classList.toggle("open");
  }
}
