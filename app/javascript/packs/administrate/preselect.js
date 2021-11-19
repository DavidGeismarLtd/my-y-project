const queryString = require('query-string');

var selects = document.getElementsByTagName("select");
var params = queryString.parse(window.location.search)
Array.from(selects).forEach(select => {
  console.log(select)
  if (params[select.name]) {
    select.value = params[select.name]
  }
});
