import { Controller } from '@hotwired/stimulus';
export default class extends Controller {
  static targets = ["form"]
  static values = {
    targetId: String
  }

  change(event) {
    event.preventDefault()

    fetch(this.formTarget.action, {
      method: this.formTarget.method,
      body: new FormData(this.formTarget),
      headers: {
        'X-CSRF-Token': document.querySelector('meta[name="csrf-token"]').content
      }
    })
    .then(response => response.text())
    .then(html => {
      // update part of the page
      // the example will update an element with the id 'my-element' with the response
      document.querySelector('#my-element').innerHTML = html
    })
  }

  // filter(){
  //   const filters = this.activeFiltersText();
  //   document.querySelectorAll(`#${this.targetIdValue} tbody tr`).forEach((tr) => {
  //     if (this.includesAnyFilter(tr, filters)){
  //       tr.classList.remove('hidden')
  //     } else {
  //       tr.classList.add('hidden')
  //     }
  //   })
  // }

  // toggleActive() {
  //   const target = event.currentTarget
  //   if (target.classList.contains('active')){
  //     target.classList.remove('active', 'bg-primary');
  //     target.classList.add('bg-gray-200')
  //   } else {
  //     target.classList.add('active', 'bg-primary')
  //     target.classList.remove('bg-gray-200')
  //   }
  // }

  // includesAnyFilter(tr, filters){
  //   const trIncludesFilter = filters.every(filter => {
  //     if (tr.textContent.trim().includes(filter.trim())) {
  //       return true
  //     }
  //   });
  //   return trIncludesFilter
  // }

  // activeFilters(){
  //   const activeFilters = this.filterTargets.filter((filter) => {
  //     return filter.classList.contains('active')
  //   })
  //   return activeFilters
  // }

  // activeFiltersText(){
  //   const textFilters = this.activeFilters().map((filter) => {
  //     return filter.textContent;
  //   })
  //   return textFilters
  // }
}
