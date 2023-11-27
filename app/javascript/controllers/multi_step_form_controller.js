// app/javascript/controllers/multi_step_form_controller.js
import { Controller } from '@hotwired/stimulus';

export default class extends Controller {
  static targets = ["step", "progressiveRevealNext"]
  static values = { stepBehavior: String }

  initialize() {
    // Hide all steps initially, except the first one
    this.hideAllSteps();
    this.showStep(0);
    this.updateNavigation(0); // Initialize navigation on the first step
  }

  hideAllSteps() {
    this.stepTargets.forEach((el) => {
      el.classList.add("hidden");
    });
    this.stepTargets.forEach((el) => {
      el.classList.remove("active");
    });
  }

  showStep(index) {
    if (this.stepTargets[index]) {
      this.stepTargets.forEach((el, stepIndex) => {
        const isLastStep = stepIndex === this.stepTargets.length - 1;
        const isCurrentStep = stepIndex === index;
        const isCompletedStep = stepIndex < index && this.stepBehaviorValue === 'progressive_reveal';
  
        // In progressive reveal, only hide steps that have not been reached yet
        el.classList.toggle("hidden", !(isCurrentStep || isCompletedStep));
        el.classList.toggle("active", isCurrentStep);
  
        // Check for a 'Next' button within this step
        const nextButton = el.querySelector('[data-multi-step-form-target="progressiveRevealNext"]');
        if (nextButton) {
          // Show the 'Next' button only if it is the current step and not the last step
          nextButton.classList.toggle("hidden", !isCurrentStep || isLastStep);
        }
      });
  
      this.updateNavigation(index);
    }
  }

  next() {
    event.preventDefault();

    let currentIndex = this.stepTargets.findIndex(el => el.classList.contains("active"));
    if (this.validateStep(this.stepTargets[currentIndex])) {
      if (currentIndex < this.stepTargets.length - 1) {
        if (this.stepBehaviorValue === 'progressive_reveal') {
          // Mark current step as completed
          debugger
          this.stepTargets[currentIndex].classList.add("completed");
        }
        this.showStep(currentIndex + 1);
      }
    } else {
      // Handle validation failure
    }
  }

  previous() {
    event.preventDefault();

    let currentIndex = this.stepTargets.findIndex(el => el.classList.contains("active"));
    if (currentIndex > 0) {
      this.showStep(currentIndex - 1);
    }
  }

  validateStep(stepElement) {
    let isValid = true;
    const requiredInputs = stepElement.querySelectorAll('input[required], select[required], textarea[required]');
    
    requiredInputs.forEach(input => {
      // Find or create the error message element
      let parentDiv = input.parentElement;
      let errorMessage = parentDiv.querySelector('.error-message');
      if (!errorMessage) {
        errorMessage = document.createElement('div');
        errorMessage.classList.add('error-message');
        parentDiv.appendChild(errorMessage);
      }
  
      if (!input.value.trim()) {
        errorMessage.textContent = 'This field is required'; // Customize this message as needed
        input.classList.add('error');
        isValid = false;
      } else {
        input.classList.remove('error');
        errorMessage.textContent = '';
      }
    });
  
    return isValid;
  }

  updateNavigation(activeIndex) {
    const navLinks = document.querySelectorAll('nav[aria-label="Progress"] a');
    navLinks.forEach((link, index) => {
      link.classList.remove("active");
      if (index === activeIndex) {
        link.classList.add("active");
      }
    });
  }

  getCurrentStepIndex() {
    return this.stepTargets.findIndex(el => el.classList.contains("active"));
  }
  
}
