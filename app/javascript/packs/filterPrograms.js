const queryString = require('query-string');

let filterCache = {
  skill_ids: [],
  language_ids: []
}

const filterPrograms = (filterCache) => {
  fetch(
    `/filter-programs?${queryString.stringify(filterCache, { arrayFormat: 'bracket' })}`,{
    headers: {"X-Requested-With": "XMLHttpRequest" }
  })
  .then(response => response.text())
  .then(data => document.getElementById('program-list').innerHTML = data)
}

const filters = document.getElementsByClassName('filter')

const removeFilterFromCache = (filter) => {
  let cache = filterCache[`${filter.getAttribute('data-param')}_ids`]
  const index = cache.indexOf(filter.getAttribute('data-id'));
  if (index > -1) {
    cache.splice(index, 1);
  }
  filter.classList.remove('active')
}

const addFilterToCache = (filter) => {
  filterCache[`${filter.getAttribute('data-param')}_ids`].push(filter.getAttribute('data-id'))
  filter.classList.add('active')
}

const handleCache = (filter) => {
  if (filter.classList.contains('active')) {
    removeFilterFromCache(filter)
  } else {
    addFilterToCache(filter)
  }
}
Array.from(filters).forEach(filter => {
  filter.addEventListener('click', () => {
    handleCache(filter)
    filterPrograms(filterCache)
  })
})
