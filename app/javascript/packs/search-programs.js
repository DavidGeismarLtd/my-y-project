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

  const skillParam = () => {
    var url_string = window.location.href;
    var url = new URL(url_string);
    console.log(url)
    url.searchParams.get("skill");
  }
  const searchProgramsRequest = (searchField) => {
    console.log(skillParam())
    axios.post('/programs/search.js', {
      programs: {
        searchTerm: searchField.value,
        activeFilters: [ skillParam() ]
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
