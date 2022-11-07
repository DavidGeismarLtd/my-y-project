import { Controller } from '@hotwired/stimulus';
import tippy from 'tippy.js';
import 'tippy.js/dist/tippy.css';

export default class extends Controller {
  static targets = ['tippy']
  static values = {
    content: String,
    placement: { type: String, default: 'right-start' },
    targetSelector: String,
    shouldRender: { type: Boolean, default: true },
    allowHTML: { type: Boolean, default: true },
    arrow: { type: Boolean, default: true },
    theme:  { type: String, default: 'light' },

  }

  connect() {
    this.init()
  }

  init(){
    if (!this.shouldRenderValue) { return; }
    tippy(this.tippyTarget, {
      content: this.contentValue,
      placement: this.placementValue,
      allowHTML: true,
      arrow: true,
      theme: 'light',
    });
  }
}
