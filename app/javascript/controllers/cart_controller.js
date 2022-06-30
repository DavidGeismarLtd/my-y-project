import { Controller } from '@hotwired/stimulus';
import Rails from '@rails/ujs';
export default class extends Controller {
  static targets = ["total", "form"]
  static values = {
    currency: String,
  }

  connect() {
    console.log("hello from StimulusJS")
  }

  update(){
    this.totalTarget.textContent = this.humanizedTotal();
    Rails.ajax({
      url: "/reset-cart",
      type: "post",
      data: {},
      success: function(data) { console.log('success') },
      error: function(data) { console.log('error') }
    })
    // Rails.fire(this.formTarget, 'submit')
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
