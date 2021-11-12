let filterCache = []
let buildParams = (filter) => {
  return `&${filter.getAttribute('data-param')}_ids[]=${filter.getAttribute('data-id')}`
}
const filterPrograms = (filterCache) => {
  fetch(`/filter-programs?${filterCache.join('&')}`)
  .then(response => response.text())
  .then(data => document.getElementById('program-list').innerHTML = data)
}
const filters = document.getElementsByClassName('filter')
const removeFilterFromCache = (filter) => {
  filterCache = filterCache.filter(item => item !== buildParams(filter))
  filter.classList.remove('active')
}

const addFilterToCache = (filter) => {
  filterCache.push(buildParams(filter))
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
