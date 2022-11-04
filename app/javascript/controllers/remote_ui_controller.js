import { Controller } from '@hotwired/stimulus';
import axios from 'axios';

export default class extends Controller {
  static values = {
    containerSelector: String,
    url: String,
    params: Object,
    uiLoaded: { type: Boolean, default: false }
  }

  fetchUI(){
    if (this.uiLoadedValue) { return; }
    axios.post(this.urlValue, this.paramsValue)
    .then((response) => {
      this.uiLoadedValue = true
      this.container().innerHTML = response.data
    }).catch((err) => {
      this.uiLoadedValue = false
      this.displayError()
    })
  }

  container() {
    return document.querySelector(this.containerSelectorValue);
  }

  displayError(){
    this.container().innerHTML = this.errorTemplate()
  }

  errorTemplate() {
    return `<p class='text-red-500'>An error happened, please try again later</p>`
  }
}
