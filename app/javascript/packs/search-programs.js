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
});
