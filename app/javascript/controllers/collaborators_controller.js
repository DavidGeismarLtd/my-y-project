import { Controller } from '@hotwired/stimulus';
import Rails from '@rails/ujs';
import { openModal } from 'packs/modal.js';
import axios from 'axios'
export default class extends Controller {
  connect() {
    console.log("hello from StimulusJS")
  }

  fetchModalContent(){
    const dataset = event.target.dataset;
    axios.post(`/partials/enroll-collaborators-modal`, {
      locale: document.body.dataset.locale,
      product_id: dataset.productId,
      organization_id: dataset.organizationId,
      learning_item_global_id: dataset.learningItemGlobalId
    })
    .then(function (response) {
      const modal = openModal('enroll-collaborator-modal')
      modal.querySelector(".modal-content").innerHTML = response.data;
    })
    .catch(function (error) {
      console.log(error);
    });
  }
}
