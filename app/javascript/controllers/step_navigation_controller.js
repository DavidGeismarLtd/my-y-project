// step_navigation_controller.js
// this controller is should wrapp :
// - steps (each step includes previous and next buttons)
// - progress bar
//  the controller is responsible for :
// - showing the current_step
// - hiding all the other steps
// - updating the progress bar

import { Controller } from '@hotwired/stimulus';

export default class extends Controller {
  static targets = ["step", "navigationLink", "previousButton", "nextButton"]
  static values = { currentIndex: Number, default: 0 }

  connect() {
    this.showStep(this.currentIndexValue);
  }

  showStep(index) {
    this.currentIndexValue = index; // Keep track of the current index
    this.stepTargets.forEach((el, i) => {
      el.classList.toggle("hidden", i !== index);
      el.classList.toggle("active", i === index);
    });

    this.updateNavigationLinks(index);
    this.updateNavigationButtons(index);
  }

  next() {
    if (this.currentIndexValue < this.stepTargets.length - 1) {
      this.showStep(this.currentIndexValue + 1);
    }
  }

  previous() {
    if (this.currentIndexValue > 0) {
      this.showStep(this.currentIndexValue - 1);
    }
  }

  updateNavigationLinks(activeIndex) {
    this.navigationLinkTargets.forEach((link, index) => {
      link.classList.toggle("active", index === activeIndex);
    });
  }

  updateNavigationButtons(index) {
    const isLastStep = index === this.stepTargets.length - 1;
    const isFirstStep = index === 0;

    if (this.hasPreviousButtonTarget) {
      this.previousButtonTarget.classList.toggle("hidden", isFirstStep);
    }
    
    if (this.hasNextButtonTarget) {
      this.nextButtonTarget.classList.toggle("hidden", isLastStep);
    }
  }
}
