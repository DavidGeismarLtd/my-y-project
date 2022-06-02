import { Controller } from '@hotwired/stimulus';
import Rails from '@rails/ujs';
export default class extends Controller {
  static targets = ["total", "quantity"]

  connect() {
    console.log("hello from StimulusJS")
  }

  update(){
    debugger
    this.quantityTargets
  }
}
