// isolated_steps_controller.js
import { Controller } from '@hotwired/stimulus';

export default class extends Controller {
  static targets = ["step"]

  showStep(index) {
    this.stepTargets.forEach((el, i) => {
      el.classList.toggle("hidden", i !== index);
      el.classList.toggle("active", i === index);
    });
  }
}
