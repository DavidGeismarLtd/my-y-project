import { Controller } from '@hotwired/stimulus';
import axios from 'axios'

export default class extends Controller {
  static targets = ["remoteModal"]

  removeRemoteModals(event){
    // // remove remote modal if click is not on remote modal or remote modal children

    // // remove remote modal if click is not on remote modal or remote modal children
    // this.remoteModalTargets.forEach((remoteModal) => {
    //   if (!remoteModal.contains(event.target)) {
    //   remoteModal.remove()
    // }
  }
}
