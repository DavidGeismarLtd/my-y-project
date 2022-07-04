import Reveal from 'stimulus-reveal-controller'

export default class extends Reveal {
  static targets = [ "item" ]
  static values = {
    moreText: String,
    lessText: String,
   }
  connect() {
    super.connect()
    console.log('Do what you want here.')
  }

  toggle(){
    super.toggle()
    if (this.itemTarget.classList.contains(this.hiddenClass)) {
      event.target.textContent = this.moreTextValue
    } else {
      event.target.textContent = this.lessTextValue
    }
  }
}
