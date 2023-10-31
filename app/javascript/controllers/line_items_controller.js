// line_items_controller.js
import { Controller } from '@hotwired/stimulus';

export default class extends Controller {
  static targets = ["lineItem"];

  addLineItem(event) {
    event.preventDefault();
    let content = document.getElementById("line-item-template").innerHTML;
    content = content.replace(/NEW_RECORD/g, new Date().getTime());
    this.element.insertAdjacentHTML('afterbegin', content);
  }

  removeLineItem(event) {
    event.preventDefault();
    event.target.closest(".nested-fields").remove();
  }
}