import { Controller } from '@hotwired/stimulus';
import '@selectize/selectize/dist/js/selectize.min.js'
import '@selectize/selectize/dist/css/selectize.css'
export default class extends Controller {
  static values = {
    translations: Object,
  }
  connect() {
    const _that = this
    $("select").each(function() {
      const placeholder = _that.translationsValue?.[$(this).attr('id')] ?? $(this).closest('.field-unit').find('label').text()
      const parent = $(this).closest('.field-unit')
      $(this).selectize({
        ...$(this).attr('multiple') && {plugins: ['remove_button']},
        dropdownParent: parent,
        placeholder: placeholder
      });
    });
  }
}
