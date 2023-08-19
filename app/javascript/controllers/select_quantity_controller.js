import { Controller } from '@hotwired/stimulus';

export default class extends Controller {
  static targets = ["number", "total"]
  static values = {
    currency: String,
   unitPrice: Number
  }

  increment() {
    event.preventDefault()
    this.numberTarget.value = parseInt(this.numberTarget.value) + 1
    this.updateTotal()
  }

  decrement() {
    event.preventDefault()
    if (this.numberTarget.value > 0) {
      this.numberTarget.value = parseInt(this.numberTarget.value) - 1
      this.updateTotal()
    }
  }

  updateTotal() {
    const totalCents = this.unitPriceValue * parseInt(this.numberTarget.value)
    this.totalTarget.textContent = this.priceWithCurrencyInUnits(totalCents, this.currencyValue)
  }


  priceWithCurrencyInUnits(total_cents, currency){
    var element = document.querySelector('[data-locale]'); // Gets the first matching element
    var locale = element.dataset.locale;
    var price = parseFloat(total_cents) / 100.0
    var formattedPrice = price.toLocaleString(locale, { style: 'currency', currency: currency });

    return formattedPrice;
  }
}