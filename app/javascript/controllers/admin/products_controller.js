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
    "priceRecurringInterval",
    "riseUpSessionGroups",
    "threeSixtyLearningSessions",
    "threeSixtyLearningPathSessions"
  ]
  static values = {
    lmsType: String,
  }

  connect() {
    // shows or hide cpf link based on the type of product funding selected
    this.handleFundingUI()
    this.handleCheckoutTypeUI()
    this.handleCustomSessionsSelectionFieldsUI()
    this.handleSessionSelectionModeUI()
  }



  handleFundingUI(){
    this.productFundingInput = document.getElementById('product_funding')
    this.productFundingInput.selectize.on('change', () => this.handleDisplayFieldsProductFunding())
    this.handleDisplayFieldsProductFunding()
  }

  // shows or hide cpf link based on the type of product funding selected
  handleDisplayFieldsProductFunding(){
    if (this.productFundingInput.value == 'cpf') {
      this.cpfTrainingUrlTarget.classList.remove('hidden')
    } else {
      this.cpfTrainingUrlTarget.classList.add('hidden')
    }
  }

  handleCheckoutTypeUI(){
    this.checkoutTypeSelector = document.getElementById('product_stripe_checkout_mode')
    this.handleDisplayFieldsCheckoutType()
    this.checkoutTypeSelector.selectize.on('change', () => this.handleDisplayFieldsCheckoutType());
  }

  handleDisplayFieldsCheckoutType(){
    let value = this.checkoutTypeSelector.value
    if (value == 'payment'){
      console.log('value is payment')
      this.showPaymentFields()
      this.hideSubscriptionFields()
    } else if (value == 'subscription') {
      console.log('subscription')
      this.showSubscriptionFields()
    } else if (value == 'free') {
      console.log('free')
      this.hidePaymentFields()
    }
  }

  handleCustomSessionsSelectionFieldsUI(){
    this.learningItemSelector = document.getElementById('product_learning_item_value')
    this.sessionSelectionMode = document.getElementById("product_sessions_selection_mode");
    this.sessionSelectionMode.selectize.on('change', () => this.handleDisplaySelectSessionsFields())
    this.learningItemSelector.selectize.on('change', () => this.handleDisplaySelectSessionsFields())
    this.handleDisplaySelectSessionsFields()
  }

  handleDisplaySelectSessionsFields() {
    if (this.threeSixtyLearningProgramCustomSelectionSessions()) {
      this.threeSixtyLearningSessionsTarget.classList.remove('hidden')
      this.threeSixtyLearningPathSessionsTarget.classList.add('hidden')
    }
    else if (this.threeSixtyLearningPathCustomSelectionSessions()) {
      this.threeSixtyLearningSessionsTarget.classList.add('hidden')
      this.threeSixtyLearningPathSessionsTarget.classList.remove('hidden')
    }
    else if (this.riseUpTrainingCustomSelectionSessions()) {
      this.riseUpSessionGroupsTarget.classList.remove('hidden')
    } else {
      if (this.lmsTypeValue == 'ThreeSixtyLearning') {
        this.threeSixtyLearningSessionsTarget.classList.add('hidden')
        this.threeSixtyLearningPathSessionsTarget.classList.add('hidden')
      }
      if (this.lmsTypeValue == 'RiseUp') {
        this.riseUpSessionGroupsTarget.classList.add('hidden')
      }
    }
  }

  riseUpTrainingCustomSelectionSessions(){
    return this.learningItemSelector.value.includes('RiseUp::Training') && this.sessionSelectionMode.value == 'custom'
  }

  threeSixtyLearningPathCustomSelectionSessions(){
    return this.learningItemSelector.value.includes('ThreeSixtyLearning::Path') && this.sessionSelectionMode.value == 'custom'
  }

  threeSixtyLearningProgramCustomSelectionSessions(){
    return this.learningItemSelector.value.includes('ThreeSixtyLearning::Program') && this.sessionSelectionMode.value == 'custom'
  }

  handleSessionSelectionModeUI() {
    // this.sessionsSelectionModeTarget.classList.add('hidden')
    this.learningItemSelector.selectize.on('change', () => this.handleDisplayFieldsSessionSelectionMode())
    this.handleDisplayFieldsSessionSelectionMode()
  }

  handleDisplayFieldsSessionSelectionMode(){
    let value = this.learningItemSelector.value
    if (value.includes('ThreeSixtyLearning::Program') || value.includes('ThreeSixtyLearning::Path') || value.includes('RiseUp::Training')) {
      this.sessionsSelectionModeTarget.classList.remove('hidden')
    } else {
      this.sessionSelectionMode.selectize.setValue("")
      this.sessionsSelectionModeTarget.classList.add('hidden')
    }
  }

  paymentFields(){
    return [this.priceWithoutTaxCentsTarget, this.priceCentsTarget, this.displayPriceKindTarget]
  }
  subscriptionFields(){
    return [this.priceRecurringIntervalTarget]
  }
  showPaymentFields(){
    this.paymentFields().forEach(target => target.classList.remove('hidden'))
    this.priceRecurringIntervalTarget.classList.add('hidden')
  }

  showSubscriptionFields(){
    // concat payment fields and subscription fields
    this.paymentFields().concat(this.subscriptionFields()).forEach(target => target.classList.remove('hidden'))
  }

  hidePaymentFields(){
    this.paymentFields().forEach(target => target.classList.add('hidden'))
  }

  hideSubscriptionFields(){
    this.subscriptionFields().forEach(target => target.classList.add('hidden'))
  }

}
