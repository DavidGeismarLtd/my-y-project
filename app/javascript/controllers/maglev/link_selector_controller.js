import { Controller } from '@hotwired/stimulus';

export default class extends Controller {
  goTo(event) {
    window.location.href = event.target.value
  }
}
