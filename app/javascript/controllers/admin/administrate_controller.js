import { Controller } from '@hotwired/stimulus';
import '@selectize/selectize/dist/js/selectize.min.js'
import '@selectize/selectize/dist/css/selectize.css'
export default class extends Controller {
  static values = {
    translations: Object,
  }
  connect() {
    const _that = this;
    $("select").each(function() {
      var placeholder = _that.translationsValue?.[$(this).attr('id')] ?? $(this).closest('.field-unit').find('label').text();
      console.log(placeholder);
      $(this).selectize({
        dropdownParent: "body",
        placeholder: placeholder
      });
    });
  }
}
