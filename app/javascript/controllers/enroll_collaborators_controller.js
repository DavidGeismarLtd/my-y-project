import { Controller } from '@hotwired/stimulus';
export default class extends Controller {
  static targets = [
    'selectCollaboratorsStep',
    'confirmExpectedTransactionStep',
    'finalStep',
    'selectCollaboratorsForm',
    'content',
    'submitButton',
    'form',
    'collaboratorCheckboxes'
  ]

  static stepsOrder = [
    'selectCollaborators',
    'confirmExpectedTransaction',
    'final'
  ]

  static values = { currentStep: String, default: 'selectCollaboratorsStep' }

  validate(event) {
    var formData = Object.fromEntries(new FormData(this.selectCollaboratorsFormTarget).entries());
    let collaboratorIds = formData['collaborator_ids[]']
    let learningItemGlobalProductIds = formData['learning_item_global_product_ids[]']
    if (collaboratorIds || learningItemGlobalProductIds) {
      this.submitButtonTarget.classList.add('btn-active-primary')
      this.submitButtonTarget.classList.remove('btn-disabled')
      this.submitButtonTarget.disabled = false
    } else {
      this.submitButtonTarget.classList.remove('btn-active-primary')
      this.submitButtonTarget.classList.add('btn-disabled')
      this.submitButtonTarget.disabled = true
    }
  }

  resultSelectCollaborators(event){
    // event is ajax success
    const [, , xhr] = event.detail;
    if (xhr.response.length > 0) {
      this.confirmExpectedTransactionStepTarget.classList.remove('border-gray-200')
      this.confirmExpectedTransactionStepTarget.classList.add('border-indigo-600')
      this.confirmExpectedTransactionStepTarget.classList.remove('text-gray-500')
      this.confirmExpectedTransactionStepTarget.classList.add('text-indigo-800')
      return this.contentTarget.innerHTML = xhr.response
    }

    this.resultTarget.innerHTML = '<p>No matching results found</p>'
  }

  errorSelectCollaborators(event) {
    const [, , xhr] = event.detail;
    if (xhr.status == 402){

      return alert("You don't have enough credit to perform that operation" )
    }
  }

  resultSubmitRegistrations(event){
    // event is ajax success
    const [, , xhr] = event.detail;
    if (xhr.response.length > 0) {
      this.finalStepTarget.classList.remove('border-gray-200')
      this.finalStepTarget.classList.add('border-indigo-600')
      this.finalStepTarget.classList.remove('text-gray-500')
      this.finalStepTarget.classList.add('text-indigo-800')
      return this.contentTarget.innerHTML = xhr.response
    }

    this.resultTarget.innerHTML = '<p>No matching results found</p>'
  }
}
