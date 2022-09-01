import { Controller } from '@hotwired/stimulus';
export default class extends Controller {
  static targets = ['learnerForm', 'teamForm']
  static values = {
    targetId: String
  }

  showIndividualLearnerForm(){
    console.log('learner form')
    this.learnerFormTarget.classList.remove('hidden')
    this.teamFormTarget.classList.add('hidden')
  }

  showTeamForm() {
    console.log('team form')
    this.learnerFormTarget.classList.add('hidden')
    this.teamFormTarget.classList.remove('hidden')
  }
}
