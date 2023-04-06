import { Controller } from '@hotwired/stimulus';
import Rails from '@rails/ujs';
export default class extends Controller {
  static targets = [
    "sessionsSelectionMode",
    "riseUpSessionGroups",
    "funding",
    "cpfTrainingUrl",
    "priceWithoutTaxCents",
    "priceCents",
    "displayPriceKind",
    "priceRecurringInterval"
  ]
  static values = {
    currency: String,
  }

  connect() {
    debugger
    document.addEventListener("DOMContentLoaded", function(){

      // this.threeSixtyLearningSessions = document.getElementById("product_three_sixty_learning_session_ids");
      // this.hideField(this.threeSixtyLearningSessions)

      // this.riseUpSessionGroups = document.getElementById("product_rise_up_session_group_ids");
      // this.hideField(this.riseUpSessionGroups)
      // this.threeSixtyLearningSessionPaths = document.getElementById("product_three_sixty_learning_path_session_ids");
      // this.hideField(this.threeSixtyLearningSessionPaths)
      // this.sessionSelectionMode = document.getElementById("product_sessions_selection_mode");
      // this.hideField(this.sessionSelectionMode)
      // this.learningItemSelector = document.getElementById("product_learning_item_value");
      // this.riseUpSessionGroups =  document.getElementById('product_rise_up_session_group_ids')
      // this.sessionIdsInput = document.getElementById('product_session_ids')
      // this.pathIdsInput = document.getElementById('product_path_session_ids')
      // this.checkoutModeSelector = document.getElementById('product_stripe_checkout_mode')
      // this.priceWithoutTaxInput = document.getElementById('product_price_without_tax_cents')
      // this.priceWithTaxInput = document.getElementById('product_price_cents')
      // this.paymentModeInput = document.getElementById('product_stripe_payment_mode')
      // this.displayPriceInput = document.getElementById('product_display_price_kind')
      // this.cpfLinkInput = document.getElementById('product_cpf_training_url')
      // this.priceRecurringIntervalInput = document.getElementById('product_price_recurring_interval')
      // this.learningItemSelector.selectize.on('change', this.handleDisplayFieldsLearningItemSelector);
      // this.checkoutModeSelector.selectize.on('change', this.handleDisplayFieldsPaymentMode);
      // this.productFundingInput = document.getElementById('product_funding')
      // this.productFundingInput.selectize.on('change', this.handleDisplayFieldsProductFunding)
      // this.handleDisplayFieldsProductFunding(productFundingInput.value)
      // shows or hide cpf link based on the type of product funding selected
      this.handleFundingUI()
      this.handleDisplayFieldsPaymentMode(checkoutModeSelector.value)
      this.handleDisplayFieldsLearningItemSelector(learningItemSelector.value)
    })
  }

  handleFundingUI(){
    this.cpfTrainingUrlTarget.classList.add('hidden')
    this.productFundingInput = document.getElementById('product_funding')
    this.productFundingInput.selectize.on('change', this.handleDisplayFieldsProductFunding)
    this.handleDisplayFieldsProductFunding(productFundingInput.value)
  }
  
  handleDisplayFieldsProductFunding(value){
    if (value == 'cpf') {
      this.cpfTrainingUrlTarget.remove('hidden')
    } else {
      this.cpfTrainingUrlTarget.add('hidden')
    }
  }

  handleDisplaySelectSessionsFields() {
    if (this.learningItemSelector.value == 'ThreeSixtyLearning::Program' && this.sessionSelectionMode.value == 'custom') {
      this.threeSixtyLearningSessions.parentElement.parentElement.remove('hidden')
    } else if  (this.learningItemSelector.value == 'ThreeSixtyLearning::Path' && this.sessionSelectionMode.value == 'custom') {
      this.threeSixtyLearningSessionPaths.parentElement.parentElement.remove('hidden')
      this.threeSixtyLearningSessions.parentElement.parentElement.add('hidden')
    } else if (this.learningItemSelector.value == 'RiseUp::Training' && this.sessionSelectionMode.value == 'custom') {
      riseUpSessionGroups.parentElement.parentElement.remove('hidden')
    } else {

    }
  }
  handleDisplayFieldsLearningItemSelector(){
    let value = this.learningItemSelector.value
    if (value.includes('Program')){
      this.sessionSelectionMode.parentElement.parentElement.classList.remove('hidden')
      this.pathIdsInput.parentElement.parentElement.classList.add('hidden')
      this.sessionIdsInput.parentElement.parentElement.classList.remove('hidden')
    } else if (value.includes('Group')) {
      console.log('value is a Group')
      this.sessionSelectionMode.parentElement.parentElement.classList.add('hidden')
    } else if (value.includes('Path')) {
      console.log('value is a Path')
      this.sessionSelectionMode.parentElement.parentElement.classList.remove('hidden')
      this.pathIdsInput.parentElement.parentElement.classList.remove('hidden')
      this.sessionIdsInput.parentElement.parentElement.classList.add('hidden')
    } else if (value.includes('Training')) {
      this.sessionSelectionMode.parentElement.parentElement.classList.remove('hidden')
    }
  }
  handleDisplayFieldsPaymentMode(){
    let value = this.checkoutModeSelector.value
    if (value == 'payment'){
      console.log('value is payment')
      this.showPaymentFields()
    } else if (value == 'subscription') {
      console.log('subscription')
      this.showSubscriptionFields()
    } else if (value == 'free') {
      console.log('free')
      this.hidePaymentFields()
    }
  }

  showPaymentFields(){
    [this.priceWithoutTaxInput, this.priceWithTaxInput, this.priceRecurringIntervalInput, this.displayPriceInput].forEach(input => this.showField(input))
    hideField(this.priceRecurringIntervalInput)
  }

  showSubscriptionFields(){
    [this.priceWithoutTaxInput, this.priceWithTaxInput, this.priceRecurringIntervalInput, this.displayPriceInput].forEach(input => this.showField(input))
  }

  hidePaymentFields(){
    [this.paymentModeInput, this.priceWithoutTaxInput, this.priceWithTaxInput, this.priceRecurringIntervalInput, this.displayPriceInput, this.priceRecurringIntervalInput].forEach(input => this.hideField(input))
  }

  hideField(input){
    input.parentElement.parentElement.classList.add('hidden')
  }
  showField(input){
    input.parentElement.parentElement.classList.remove('hidden')
  }

}
