import { Controller } from '@hotwired/stimulus';
import axios from 'axios';

export default class extends Controller {
  static targets = ['expandable', 'caret']
  static values = {
    programId: String,
    productId: String,
    showEnrollButton: Boolean,
    buttonType: String,
    organizationId: String,
    sessionsLoaded: { type: Boolean, default: false }
  }

  connected(){
    console.log('connected bruv')
  }

  fetchSessionsRows(){
    if (this.sessionsLoadedValue) { return; }
    axios.post('/program-sessions-details', {
      program_id: this.programIdValue,
      product_id: this.productIdValue,
      show_enroll_button: this.showEnrollButtonValue,
      button_type: this.buttonTypeValue,
      organization_id: this.organizationIdValue
    }).then((response) => {
      this.sessionsLoadedValue = true
      let html = response.data
      this.displaySessions(html)
      tippy('.collaborators-enrolled', {
        // default
        placement: 'right-start',
        allowHTML: true,
        arrow: true,
        theme: 'light',
      });
    }).catch((err) => {
      console.log(err);
    })
    // fetch sessions
    // display the UI component at the right place
  }
  displaySessions(html) {
    let sessionsContainer = document.querySelector(`.sessions-for-program-${this.programIdValue}`);
    sessionsContainer.insertAdjacentHTML(
      'afterbegin',
      html
    )
  }
}
