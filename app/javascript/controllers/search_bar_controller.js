import { Controller } from "@hotwired/stimulus";

export default class extends Controller {
  static targets = ["container"];

  grow() {
    this.containerTarget.classList.add('flex-grow')
  }
  shrink(){
    this.containerTarget.classList.remove('flex-grow')
  }
}