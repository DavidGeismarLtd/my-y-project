import LazyLoad from "vanilla-lazyload";

const queryString = require('query-string');
document.addEventListener("DOMContentLoaded", () => {
  const programList = document.getElementById('program-list')
  const filterCache = queryString.parse(location.search, { arrayFormat: 'bracket' });
  const body = document.body;
  const heroPrograms = document.getElementById('hero-programs')
  const filterProducts = (filterCache) => {
    heroPrograms.classList.add('h-screen', 'overflow-hidden')
    heroPrograms.insertAdjacentHTML(
      'afterbegin',
      `<div class="absolute h-screen bottom-0 right-0 left-0 top-0 bg-black opacity-75 flex items-center justify-center" style="z-index: 100;" id="body-filter">\
        <i class="fas fa-spinner fa-spin text-6xl text-white font-bold" style="z-index: 150;"></i>\
      </div>\
      `
    );
    let path = `?${queryString.stringify(filterCache, { arrayFormat: 'bracket' })}`
    window.history.pushState({}, '', path);
    fetch(
      path,
      { headers: {"X-Requested-With": "XMLHttpRequest" } }
    ).then(response => response.text())
     .then(data => {
       window.scrollTo(0,0);
       programList.innerHTML = data
       heroPrograms.classList.remove('h-screen', 'overflow-hidden')
       document.getElementById('body-filter').remove()
       new LazyLoad({});
     })
  }

  const filters = document.getElementsByClassName('filter')

  const removeFilterFromCache = (filter) => {
    let cache = filterCache[`${filter.getAttribute('data-param')}_ids`]
    const index = cache.indexOf(filter.getAttribute('data-slug'));
    if (index > -1) {
      cache.splice(index, 1);
    }
    filter.classList.remove('active')
  }

  const addFilterToCache = (filter) => {
    if (filterCache[`${filter.getAttribute('data-param')}_ids`]) {
      filterCache[`${filter.getAttribute('data-param')}_ids`].push(filter.getAttribute('data-slug'))
    } else {
      filterCache[`${filter.getAttribute('data-param')}_ids`] = [filter.getAttribute('data-slug')]
    }
    filter.classList.add('active')
  }

  const handleCache = (filter) => {
    if (filter.classList.contains('active')) {
      removeFilterFromCache(filter)
    } else {
      addFilterToCache(filter)
    }
  }
  // Array.from(filters).forEach(filter => {
  //   filter.addEventListener('click', () => {
  //     handleCache(filter)
  //     filterProducts(filterCache)
  //   })
  // })
})
