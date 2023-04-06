// This file is automatically compiled by Webpack, along with any other files
// present in this directory. You're encouraged to place your actual application logic in
// a relevant structure within app/javascript and only use these pack files to reference
// that code so it'll be compiled.

require("@rails/ujs").start()

// The next line you only need if you want ActiveStorage support
require("@rails/activestorage").start()


// The next two lines you only need if you want ActionText support
require("trix")
require("@rails/actiontext")
require("jquery")


require("../administrate/index")

import '@selectize/selectize/dist/js/selectize.min.js'
import '@selectize/selectize/dist/css/selectize.css'
document.addEventListener("DOMContentLoaded", function(){
  var selectizeItems = $("select").selectize({});
})
import 'controllers/admin'


document.addEventListener("DOMContentLoaded", function(){

  // var selectizeItems = $("select").selectize({});
  var localeSelector =  document.getElementById('translation_locale')
  var translateForm = document.getElementById('set-resource-translation-version-form')
  // locale handler
  if (translateForm) {
    localeSelector.selectize.on('change', value => reloadWithLocale(value));
  }



  function reloadWithLocale(value){
    let selectedLocale = value
    let url = new URL(translateForm.action)
    var search_params = url.searchParams;
    const urlParams = new URLSearchParams(url.search);
    if (urlParams.get('after_action_redirect')) {
      let newAfterActionRedirectUrl = urlParams.get('after_action_redirect').replace(/(translation_locale=).*/,'$1' + selectedLocale)
      search_params.set('after_action_redirect', newAfterActionRedirectUrl)
    }

    search_params.set('translation_locale', selectedLocale)
    url.search = search_params.toString();
    var new_url = url.toString();
    window.location = new_url
  }
})
