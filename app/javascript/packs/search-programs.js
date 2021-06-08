import axios from 'axios'
// Originally inspired by  David Walsh (https://davidwalsh.name/javascript-debounce-function)

// Returns a function, that, as long as it continues to be invoked, will not
// be triggered. The function will be called after it stops being called for
// `wait` milliseconds.
const debounce = (func, wait) => {
  let timeout;
  return function executedFunction(...args) {
    const later = () => {
      clearTimeout(timeout);
      func(...args);
    };
    clearTimeout(timeout);
    timeout = setTimeout(later, wait);
  };
};
document.addEventListener("turbolinks:load", () => {
  let searchFields = document.getElementsByClassName("search-programs");
  let activeFilters = document.getElementsByClassName('active-filter-tag')

  let programList = document.getElementById('program-list')
  const insertLoader = () => {
    programList.innerHTML = '<div class="fa-3x text-center h-screen"> <i id="loader" class="fas fa-circle-notch fa-spin"></i></div>';
  }
  const searchPrograms = (searchField) => {
    console.log('searchiin with debounce...')
    insertLoader();
    setTimeout(
      () =>  searchProgramsRequest(searchField),
      500
    )
  }

  const searchProgramsRequest = (searchField) => {
    axios.post('/programs/search.js', {
      programs: {
        searchTerm: searchField.value,
        activeFilters: [...activeFilters].map(filter => filter.getAttribute('data-value'))
      }
    })
    .then(function (response) {
      programList.innerHTML = response.data;
    })
  }

  Array.from(searchFields).forEach(searchField =>
    searchField.addEventListener(
      "keyup",
       () => searchPrograms(searchField),
    )
  )

  var filterByTag = function() {
    this.classList.toggle('active-filter-tag')
    searchPrograms()
  };
  const searchFilters = document.getElementsByClassName("filter-tag");
  Array.from(searchFilters).forEach(function(searchFilter) {
    searchFilter.addEventListener('click', filterByTag);
  });
});
