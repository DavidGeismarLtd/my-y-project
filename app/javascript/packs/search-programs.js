import axios from 'axios';
import { debounce, loaderTemplate } from './utilities';

document.addEventListener("turbolinks:load", () => {
  let searchFields = document.getElementsByClassName("search-programs");
  let activeFilters = document.getElementsByClassName('active-filter-tag')

  let programList = document.getElementById('program-list')
  const insertLoader = () => {
    programList.innerHTML = loaderTemplate();
  }
  const searchPrograms = (searchField) => {
    insertLoader();
    searchProgramsRequest(searchField);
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

  Array.from(searchFields).forEach(searchField => {
    const debounced = debounce(
      () => searchPrograms(searchField),
      500
    )
    searchField.addEventListener(
      "keyup",
       debounced
    )
  })
});
