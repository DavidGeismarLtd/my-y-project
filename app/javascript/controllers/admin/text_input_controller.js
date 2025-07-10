import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["input", "clear"]

  clear() {
    this.inputTarget.value = ''
    this.inputTarget.focus()
  }
}