import { Controller } from '@hotwired/stimulus';

export default class extends Controller {
  static targets = ["infoBox", "infoBoxTitle", "infoBoxDescription"];
  static values = { steps: Array, currentStepIndex: Number };

  connect() {
    this.showCurrentStep();
  }

  showCurrentStep() {
    const currentStep = this.stepsValue[this.currentStepIndexValue];
    if (!currentStep) return;
  
    this.infoBoxTitleTarget.textContent = currentStep.title;
    this.infoBoxDescriptionTarget.innerHTML = currentStep.description;
  
    const elementToAttach = document.getElementById(currentStep.id);
    if (elementToAttach) {
      elementToAttach.appendChild(this.infoBoxTarget);
      this.infoBoxTarget.classList.remove('hidden');
      this.infoBoxTarget.style.position = 'absolute'; // Reset to default if it was previously centered
    } else {
      // Center the infobox in the middle of the window
      document.body.appendChild(this.infoBoxTarget);
      this.infoBoxTarget.classList.remove('hidden');
      this.centerInfoBox();
    }
  }
  
  centerInfoBox() {
    this.infoBoxTarget.style.position = 'fixed';
    this.infoBoxTarget.style.top = '50%';
    this.infoBoxTarget.style.left = '50%';
    this.infoBoxTarget.style.transform = 'translate(-50%, -50%)';
  }
  

  nextStep() {
    this.currentStepIndexValue++;
    if (this.currentStepIndexValue >= this.stepsValue.length) {
      this.finishWizard();
    } else {
      this.showCurrentStep();
      this.updateProgressOnServer(this.currentStepIndexValue);
    }
  }

  closeWizard() {
    this.infoBoxTarget.classList.add('hidden');
    this.stopWizardOnServer();
  }

  finishWizard() {
    this.infoBoxTarget.classList.add('hidden');
    // Optionally, mark the wizard as completed on the server
  }

  updateProgressOnServer(stepIndex) {
    // Send AJAX request to update the user's current step
  }

  stopWizardOnServer() {
    // Send AJAX request to mark the wizard as stopped
  }
}
