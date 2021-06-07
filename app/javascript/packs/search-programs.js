import axios from 'axios'

document.addEventListener("turbolinks:load", () => {
  let searchFields = document.getElementsByClassName("search-programs");
  let activeFilters = document.getElementsByClassName('active-filter-tag')

  let programList = document.getElementById('program-list')

  const searchPrograms = (searchField) => {
    programList.innerHTML = '<div class="fa-3x text-center h-screen"> <i id="loader" class="fas fa-circle-notch fa-spin"></i></div>';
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
      () => searchPrograms(searchField)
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
