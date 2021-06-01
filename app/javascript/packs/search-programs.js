import axios from 'axios'

document.addEventListener("turbolinks:load", () => {
  let searchField = document.getElementById("search-programs");
  let activeFilters = document.getElementsByClassName('active-filter-tag')


  const searchPrograms = () => {
    axios.post('/programs/search.js', {
        programs: {
          searchTerm: searchField.value,
          activeFilters: [...activeFilters].map(filter => filter.getAttribute('data-value'))
        }
    })
    .then(function (response) {
      document.getElementById("program-list").innerHTML = response.data;
    })
  }
  searchField.addEventListener(
    "keyup",
    searchPrograms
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
