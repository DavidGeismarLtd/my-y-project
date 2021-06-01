import axios from 'axios'

document.addEventListener("turbolinks:load", () => {
  const searchField = document.getElementById("search-programs");
  const searchPrograms = (event) => {
    const searchTerm = searchField.value
    console.log(searchTerm)
    axios.post('/programs/search.js', {
        programs: {
          searchTerm: searchTerm,
        }
    })
    .then(function (response) {
      document.getElementById("program-list").innerHTML = response.data;
    })
  }
  searchField.addEventListener(
    "keyup",
    () => searchPrograms()
  )

  var filterByTag = function() {
    this.classList.toggle('active-filter-tag')
    let activeFilters = document.getElementsByClassName('active-filter-tag')
    activeFilters = [...activeFilters].map(filter => filter.getAttribute('data-value'))
    axios.post('/programs/search.js', {
        programs: {
          filters: activeFilters,
        }
    })
    .then(function (response) {
      document.getElementById("program-list").innerHTML = response.data;
    })
  };
  const searchFilters = document.getElementsByClassName("filter-tag");
  Array.from(searchFilters).forEach(function(searchFilter) {
    searchFilter.addEventListener('click', filterByTag);
  });
});
