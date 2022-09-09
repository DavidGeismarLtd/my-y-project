import { Controller } from '@hotwired/stimulus';
export default class extends Controller {
  static targets = [
    'steps'
    'finalStep',
    'confirmExpectedTransactionStep',
    'selectCollaboratorsForm'
    'selectCollaboratorsStep',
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

  selectCollaboratorSubmit(){
    Rails.fire(this.selectCollaboratorsFormTarget, 'submit')
  }

  resultSelectCollaborator(event){
    // event is ajax success
    const response = event.detail[0].body.innerHTML
    if (response.length > 0) {
      this.currentStepValue = 'confirmExpectedTransactionStep'
      return this.displayTarget.innerHTML = data
    }

    this.resultTarget.innerHTML = '<p>No matching results found</p>'
  }

  errorSelectCollaborator(event) {
    // handle ajax error
  }

  resultSubmitRegistrations(event){
    // event is ajax success
    const response = event.detail[0].body.innerHTML
    if (response.length > 0) {
      this.currentStepValue = 'finalStep'
      return this.displayTarget.innerHTML = data
    }

    this.resultTarget.innerHTML = '<p>No matching results found</p>'
  }

  highlightCurrentStep {
    // remove active class from other steps
    // adds active class to currentStep
    this.send(`${this.currentStepValue}Target`).addClass('active')

    // should highlight the curren step
  }
}
