import { Controller } from '@hotwired/stimulus';
export default class extends Controller {
  static targets = [
    'nextStepButton',
    'finalStepContainer',
    'firstStepContainer',
    'backStepButton',
    'submitButton',
    'cpfForm',
  ]

  validateFirstStep(event) {
    let contactKindField = this.cpfFormTarget.querySelector("select[name='ticket[contact_kind]']")
    let contactLevelFied = this.cpfFormTarget.querySelector("select[name='ticket[contact_level]']")
    if (contactKindField.value.length > 0 && contactLevelFied.value.length > 0){
      this._next()
    } else {
      if (contactKindField.value.length == 0) {
        contactKindField.classList.add('border-red-500')
        contactKindField.insertAdjacentHTML(
          'afterend',
          "<span class='text-sm text-red-500'>Please select somehing</span>"
        )
      } else {
        contactKindField.classList.remove('border-red-500')
      }
      if (contactLevelField.value.length == 0) {
        contactLevelField.classList.add('border-red-500')
        contactLevelField.insertAdjacentHTML(
          'afterend',
          "<span class='text-sm text-red-500'>Please select somehing</span>"
        )
      } else {
        contactLevelField.classList.remove('border-red-500')
      }
    }

    // let collaboratorIds = formData['collaborator_ids[]']
    // let learningItemGlobalProductIds = formData['learning_item_global_product_ids[]']
    // if (collaboratorIds || learningItemGlobalProductIds) {
    //   this.submitButtonTarget.classList.add('btn-active-primary')
    //   this.submitButtonTarget.classList.remove('btn-disabled')
    //   this.submitButtonTarget.disabled = false
    // } else {
    //   this.submitButtonTarget.classList.remove('btn-active-primary')
    //   this.submitButtonTarget.classList.add('btn-disabled')
    //   this.submitButtonTarget.disabled = true
    // }
  }

  // resultSelectCollaborators(event){
  //   // event is ajax success
  //   const [, , xhr] = event.detail;
  //   if (xhr.response.length > 0) {
  //     this.confirmExpectedTransactionStepTarget.classList.remove('border-gray-200')
  //     this.confirmExpectedTransactionStepTarget.classList.add('border-bg-primary')
  //     this.confirmExpectedTransactionStepTarget.classList.remove('text-gray-500')
  //     this.confirmExpectedTransactionStepTarget.classList.add('bg-primary-as-text')
  //     return this.contentTarget.innerHTML = xhr.response
  //   }
  //
  //   this.resultTarget.innerHTML = '<p>No matching results found</p>'
  // }

  // errorSelectCollaborators(event) {
  //   const [, , xhr] = event.detail;
  //   if (xhr.status == 402){
  //     // TODO add i18n yarn package https://stackoverflow.com/questions/59181356/how-to-use-i18n-js-with-webpacker-in-rails-6
  //     return alert("You don't have enough credit to perform that operation" )
  //   }
  // }

  back(event) {
    this.backStepButtonTarget.classList.add('hidden')
    this.firstStepContainerTarget.classList.remove('hidden')
    this.finalStepContainerTarget.classList.add('hidden')
    this.nextStepButtonTarget.classList.remove('hidden')
    this.submitButtonTarget.classList.add('hidden')
  }

  _next() {
    this.backStepButtonTarget.classList.remove('hidden')
    this.firstStepContainerTarget.classList.add('hidden')
    this.finalStepContainerTarget.classList.remove('hidden')
    this.nextStepButtonTarget.classList.add('hidden')
    this.submitButtonTarget.classList.remove('hidden')
  }
}
