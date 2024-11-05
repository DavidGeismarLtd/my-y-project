// app/javascript/controllers/collapse_controller.js

import { Controller } from '@hotwired/stimulus';

export default class extends Controller {
  static targets = ["menu", "caret"]

  toggle(e) {
    e.preventDefault();
    // Toggle open/close by controlling max-height
    const maxHeight = this.menuTarget.style.maxHeight
    this.menuTarget.style.maxHeight = maxHeight === "0px" || maxHeight === "" ? this.menuTarget.scrollHeight + "px" : "0px"

    // Rotate caret based on state
    this.caretTarget.classList.toggle("rotate-180")
  }
}