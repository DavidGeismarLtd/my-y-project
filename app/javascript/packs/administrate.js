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
import 'controllers/admin'


document.addEventListener("DOMContentLoaded", function(){

  var selectizeItems = $("select").selectize({});
  var localeSelector =  document.getElementById('translation_locale')
  var translateForm = document.getElementById('set-resource-translation-version-form')
  // locale handler
  if (translateForm) {
    localeSelector.selectize.on('change', value => reloadWithLocale(value));
  }

  var learningItemSelector = document.getElementById("product_learning_item_value");
  var riseUpSessionGroups =  document.getElementById('product_rise_up_session_group_ids')
  var sessionIdsInput = document.getElementById('product_session_ids')
  var pathIdsInput = document.getElementById('product_path_session_ids')
  var checkoutModeSelector = document.getElementById('product_stripe_checkout_mode')
  var priceWithoutTaxInput = document.getElementById('product_price_without_tax_cents')
  var priceWithTaxInput = document.getElementById('product_price_cents')
  var paymentModeInput = document.getElementById('product_stripe_payment_mode')
  var displayPriceInput = document.getElementById('product_display_price_kind')
  var productFundingInput = document.getElementById('product_funding')
  var cpfLinkInput = document.getElementById('product_cpf_training_url')
  var priceRecurringIntervalInput = document.getElementById('product_price_recurring_interval')
  learningItemSelector.selectize.on('change', value => handleDisplayFieldsLearningItemSelector(value));
  checkoutModeSelector.selectize.on('change', value => handleDisplayFieldsPaymentMode(value) );
  productFundingInput.selectize.on('change', value => handleDisplayFieldsProductFunding(value))
  handleDisplayFieldsProductFunding(productFundingInput.value)
  handleDisplayFieldsPaymentMode(checkoutModeSelector.value)
  handleDisplayFieldsLearningItemSelector(learningItemSelector.value)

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
  function handleDisplayFieldsProductFunding(value){
    if (value == 'cpf') {
      cpfLinkInput.parentElement.parentElement.classList.remove('hidden')
    } else {
      cpfLinkInput.parentElement.parentElement.classList.add('hidden')
    }
  }
  function handleDisplayFieldsLearningItemSelector(value){
    if (value.includes('Program')){
      pathIdsInput.parentElement.parentElement.classList.add('hidden')
      sessionIdsInput.parentElement.parentElement.classList.remove('hidden')
    } else if (value.includes('Group')) {
      console.log('value is a Group')
    } else if (value.includes('Path')) {
      console.log('value is a Path')
      pathIdsInput.parentElement.parentElement.classList.remove('hidden')
      sessionIdsInput.parentElement.parentElement.classList.add('hidden')
    } else if (value.includes('Training')) {
      riseUpSessionGroups.parentElement.parentElement.classList.remove('hidden')
    }
  }
  function handleDisplayFieldsPaymentMode(value){
    if (value == 'payment'){
      console.log('value is payment')
      showPaymentFields()
    } else if (value == 'subscription') {
      console.log('subscription')
      showSubscriptionFields()
    } else if (value == 'free') {
      console.log('free')
      hidePaymentFields()
    }
  }

  function showPaymentFields(){
    [priceWithoutTaxInput, priceWithTaxInput, priceRecurringIntervalInput, displayPriceInput].forEach(input => showField(input))
    hideField(priceRecurringIntervalInput)
  }

  function showSubscriptionFields(){
    [priceWithoutTaxInput, priceWithTaxInput, priceRecurringIntervalInput, displayPriceInput].forEach(input => showField(input))
  }

  function hidePaymentFields(){
    [paymentModeInput, priceWithoutTaxInput, priceWithTaxInput, priceRecurringIntervalInput, displayPriceInput, priceRecurringIntervalInput].forEach(input => hideField(input))
  }

  function hideField(input){
    input.parentElement.parentElement.classList.add('hidden')
  }
  function showField(input){
    input.parentElement.parentElement.classList.remove('hidden')
  }
})
