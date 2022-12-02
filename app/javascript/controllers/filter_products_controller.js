import { Controller } from '@hotwired/stimulus';
import LazyLoad from "vanilla-lazyload";
const queryString = require('query-string');
export default class extends Controller {
  static targets = ["filter", "collection", "loaderContainer"]
  static values = {
    baseUrl: String
  }

  connect(){
    console.log('connected')
    debugger
  }

  filter(event){
    if (this.loaderContainerTarget){ this._insertLoader() }
    let cache = this._filterCache();
    this._handleCache(event.currentTarget, cache)
    let path = `?${queryString.stringify(cache, { arrayFormat: 'bracket' })}`
    window.history.pushState({}, '', path);
    this._fetchFilteredProducts()
      .then(response => response.text())
      .then(data => this._handleHtmlResponse(data))
    if (this.loaderContainerTarget){ this._removeLoader() }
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
  _buildQueryParams(){
    const activeFilters = this.filterTargets.filter((filter) => filter.classList.contains('active'))
  }
  _removeLoader(){
    this.loaderContainerTarget.classList.remove('h-screen', 'overflow-hidden')
    document.getElementById('body-filter').remove()
  }

  _fetchFilteredProducts(){
    return fetch(
      this._buildPath(),
      { headers: {"X-Requested-With": "XMLHttpRequest" } }
    )
  }

  _buildPath(){
    return `${this.baseUrlValue}?${queryString.stringify(this._filterCache(), { arrayFormat: 'bracket' })}`
  }

  _handleHtmlResponse(data) {
    window.scrollTo(0,0);
    this.collectionTarget.innerHTML = data
    new LazyLoad({});
  }

  _filterCache(){
    return queryString.parse(location.search, { arrayFormat: 'bracket' });
  }

  _handleCache(filter, cache){
    if (filter.classList.contains('active')) {
      this._removeFilterFromCache(filter, cache)
    } else {
      this._addFilterToCache(filter, cache)
    }
  }

  _addFilterToCache(filter, cache){
    if (cache[`${filter.getAttribute('data-param')}_ids`]) {
      cache[`${filter.getAttribute('data-param')}_ids`].push(filter.getAttribute('data-slug'))
    } else {
      cache[`${filter.getAttribute('data-param')}_ids`] = [filter.getAttribute('data-slug')]
    }
    filter.classList.add('active')
  }
  //
  _removeFilterFromCache(filter, cache){
    let cachedCategory = cache[`${filter.getAttribute('data-param')}_ids`]
    const index = cachedCategory.indexOf(filter.getAttribute('data-slug'));
    if (index > -1) {
      cachedCategory.splice(index, 1);
    }
    filter.classList.remove('active')
  }
}
