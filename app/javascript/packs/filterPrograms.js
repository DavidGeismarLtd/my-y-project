const queryString = require('query-string');
document.addEventListener('DOMContentLoaded', (event) => {
  const filterCache = queryString.parse(location.search, { arrayFormat: 'bracket' });
  const activateFilters = (filterKind) => {
    if (filterCache[`${filterKind}_ids`]) {
      filterCache[`${filterKind}_ids`].forEach(filterId => {
        document.getElementById(`${filterKind}-${filterId}`).classList.add('active')
      })
    }
  }
  const filterKinds = ['skill', 'language']
  filterKinds.forEach(filterKind => activateFilters(filterKind))
  const filterPrograms = (filterCache) => {
    let path = `/programs?${queryString.stringify(filterCache, { arrayFormat: 'bracket' })}`
    window.history.pushState('filterPrograms', 'Programs', path);
    fetch(
      path,
      { headers: {"X-Requested-With": "XMLHttpRequest" } }
    ).then(response => response.text())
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
    if (filterCache[`${filter.getAttribute('data-param')}_ids`]) {
      filterCache[`${filter.getAttribute('data-param')}_ids`].push(filter.getAttribute('data-id'))
    } else {
      filterCache[`${filter.getAttribute('data-param')}_ids`] = [filter.getAttribute('data-id')]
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
  Array.from(filters).forEach(filter => {
    filter.addEventListener('click', () => {
      handleCache(filter)
      filterPrograms(filterCache)
    })
  })
})
