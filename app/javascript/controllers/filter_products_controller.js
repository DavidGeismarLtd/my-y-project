import { Controller } from '@hotwired/stimulus';
import LazyLoad from "vanilla-lazyload";
const queryString = require('query-string');
export default class extends Controller {
  static targets = ["form", "filter", "collection", "loaderContainer"]
  static values = {
    baseUrl: String
  }

  filter(event){
    event.preventDefault()
    if (this.loaderContainerTarget){ this._insertLoader() }
   
    window.history.pushState({}, '', this._formUrl());
    this._fetchFilteredProducts()
      .then(response => response.text())
      .then(data => {
        this._handleHtmlResponse(data)
        if (this.loaderContainerTarget){ this._removeLoader() }
      })
  }

  _insertLoader(){
    this.loaderContainerTarget.classList.add('h-screen', 'overflow-hidden');
    this.loaderContainerTarget.insertAdjacentHTML(
      'afterbegin',
      `<div class="absolute h-screen bottom-0 right-0 left-0 top-0 bg-black opacity-75 flex items-center justify-center" style="z-index: 100;" id="body-filter">\
        <i class="fas fa-spinner fa-spin text-6xl text-white font-bold" style="z-index: 150;"></i>\
      </div>\
      `
    );
  }

  _removeLoader(){
    this.loaderContainerTarget.classList.remove('h-screen', 'overflow-hidden')
    document.getElementById('body-filter').remove()
  }

  _fetchFilteredProducts(){
    return fetch(this._formUrl() , {
      method: this.formTarget.method,
      headers: {
        "X-Requested-With": "XMLHttpRequest",
        'X-CSRF-Token': document.querySelector('meta[name="csrf-token"]').content
      }
    })
  }

  _formUrl(){
    const formData = new FormData(this.formTarget)
    const params = new URLSearchParams();
    for (const [key, value] of formData) {
        params.append(key, value);
    }
    return this.formTarget.action + '?' + params.toString();
  }

  _handleHtmlResponse(data) {
    window.scrollTo(0,0);
    this.collectionTarget.innerHTML = data
    new LazyLoad({});
  }
}
