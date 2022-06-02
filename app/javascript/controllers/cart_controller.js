import { Controller } from '@hotwired/stimulus';
import Rails from '@rails/ujs';
export default class extends Controller {
  static targets = ["total"]
  connect() {
    console.log("hello from StimulusJS")
  }

  // update(){
  //   // let details = event.detail;
  //   // this.cartItemChildren.forEach((item) => console.log(item.totalValue))
  // }
}
