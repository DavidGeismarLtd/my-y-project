import { Controller } from '@hotwired/stimulus';
import Rails from '@rails/ujs';
export default class extends Controller {
  static targets = ['learning-items-selector']
  connect(){
    // console.log('connected frere jii')
    var learningItemSelector = document.getElementById("product_learning_item_value");
    let selectizeLearningItem = window.selectize.find(select => select.id == 'product_learning_item_value')
    debugger
    // learningItemSelector.selectize({
    //   onChange: function () {
    //     alert("Selectize event: Change");
    //   }
    // })
  }


}
