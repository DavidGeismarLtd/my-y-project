import { Controller } from '@hotwired/stimulus';
export default class extends Controller {
  static values = {
    baseUrl: String
  }

  filter(event){
    event.preventDefault()
    this.form = event.target.closest("form")
    this.form.submit();
  }

  // _insertLoader(){
  //   this.loaderContainerTarget.classList.add('h-screen', 'overflow-hidden');
  //   this.loaderContainerTarget.insertAdjacentHTML(
  //     'afterbegin',
  //     `<div class="absolute h-screen bottom-0 right-0 left-0 top-0 bg-black opacity-75 flex items-center justify-center" style="z-index: 100;" id="body-filter">\
  //       <i class="fas fa-spinner fa-spin text-6xl text-white font-bold" style="z-index: 150;"></i>\
  //     </div>\
  //     `
  //   );
  // }

  // _removeLoader(){
  //   this.loaderContainerTarget.classList.remove('h-screen', 'overflow-hidden')
  //   document.getElementById('body-filter').remove()
  // }

  // _fetchFilteredProducts(){
  //   return fetch(this._formUrl() , {
  //     method: this.form.method,
  //     headers: {
  //       "X-Requested-With": "XMLHttpRequest",
  //       'X-CSRF-Token': document.querySelector('meta[name="csrf-token"]').content
  //     }
  //   })
  // }

  // _formUrl(){
  //   const formData = new FormData(this.form)
  //   const params = new URLSearchParams();
  //   for (const [key, value] of formData) {
  //     console.log('urgh');
  //     console.log(key, value);
  //     params.append(key, value);
  //   }
  //   let currentUrl = new URL(window.location.href);
  //   currentUrl.filters = params.toString();
  //   debugger
  //   return currentUrl.toString();
  // }

  // _handleHtmlResponse(data) {
  //   window.scrollTo(0,0);
  //   this.collectionTarget.innerHTML = data
  //   new LazyLoad({});
  // }
}
