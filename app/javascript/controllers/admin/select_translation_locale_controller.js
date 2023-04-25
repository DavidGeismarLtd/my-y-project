import { Controller } from '@hotwired/stimulus';
export default class extends Controller {
  connect(){
    this.translateVersionForm = document.getElementById('set-resource-translation-version-form')
    this.selectizedTranslationSelect = document.getElementById('translation_locale').selectize
    this.selectizedTranslationSelect.on('change', () => this.reloadWithLocale())
  }

  reloadWithLocale(event){
    let selectedLocale = this.selectizedTranslationSelect.getValue()
    let url = new URL(this.translateVersionForm.action)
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
}
