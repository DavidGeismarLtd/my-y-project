import { Controller } from '@hotwired/stimulus';
import Rails from '@rails/ujs';
export default class extends Controller {
  static targets = ["totalPrice", "quantity", "element"]

  static values = {
    unitPrice: Number,
    total: Number,
    currency: String,
  }

  currencyMapping() {
    return  {
      'EUR': '€'
    }
  }

  remove(){
    this.elementTarget.remove()
    const event = new CustomEvent('cart-item-removed');
    window.dispatchEvent(event)
  }
  update(){
    this.totalPriceTarget.textContent = this.humanizedTotal();
    this.totalValue = this.totalCents();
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
    return this.unitPriceValue * this.quantityTarget.value
  }
}
