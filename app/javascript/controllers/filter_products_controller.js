import { Controller } from '@hotwired/stimulus';
export default class extends Controller {
  filter(event){
    this.form = event.target.closest("form")
    this.form.submit();
  }
}
