import { Controller } from 'stimulus';
import Rails from '@rails/ujs';
export default class extends Controller {
  connect() {
    console.log("hello from StimulusJS")
  }

  update(){
     Rails.fire(this.element, 'submit');
  }
}
