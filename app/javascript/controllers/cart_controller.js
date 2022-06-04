import { Controller } from '@hotwired/stimulus';
import Rails from '@rails/ujs';
export default class extends Controller {
  static targets = ["total"]
  static values = {
    currency: String,
  }



  connect() {
    console.log("hello from StimulusJS")
  }

  update(){
    debugger
    this.totalTarget.textContent = this.humanizedTotal();
  }

  currencyMapping() {
    return  {
      'EUR': '€'
    }
  }

  humanizedTotal(){
    return `${this.humanizedCurrency()} ${this.totalUnit()}`
  }

  humanizedCurrency(){
    return this.currencyMapping()[this.currencyValue]
  }

  totalUnit(){
    return this.totalCents() / 100.0
  }

  totalCents(){
    return this.cartItemElements().map(
      cartItemTotalValueElement => parseFloat(cartItemTotalValueElement.dataset.cartItemTotalValue)
    ).reduce(
      (previousValue, currentValue) => previousValue + currentValue,
      0
    );
  }

  cartItemElements(){
    return Array.from(document.querySelectorAll('[data-cart-item-total-value]'))
  }
}
