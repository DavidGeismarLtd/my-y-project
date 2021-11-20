const queryString = require('query-string');

var inputs = document.getElementsByTagName("input");
var params = queryString.parse(window.location.search)
Array.from(inputs).forEach(input => {
  console.log(input)
  if (params[input.name]) {
    input.value = params[input.name]
  }
});
