import { Controller } from '@hotwired/stimulus';

export default class extends Controller {
  static targets = ["infoBox", "infoBoxTitle", "infoBoxDescription"]
  static values = { 
    translations: Object,
  }

  connect() {
      this.showStep(this.currentStep); 
  }


  // Current step tracker
  currentStep = 1;
  
  showStep(stepNumber) {
    switch(stepNumber) {
      case 1:
        this.positionInfoBoxAtLogo();
        break;
      case 2:
        this.positionInfoBoxAtContactUs();
        break;
      // Add more cases for additional steps
    }
    // Update the current step
    this.currentStep = stepNumber;
  }

  updateInfoBox(step) {
    const stepData = this.translationsValue[step];
    this.infoBoxTitleTarget.innerHTML = stepData.title;
    this.infoBoxDescriptionTarget.innerHTML = stepData.description;
    // Positioning logic
    // ...
  }

  positionInfoBoxAtLogo() {
    const logoElement = document.getElementById('logo-header'); // Replace with your logo's ID
    const infoBox = this.infoBoxTarget;
    debugger
    
    // Positioning logic (adjust as necessary)
    const logoRect = logoElement.getBoundingClientRect();
    infoBox.style.top = `${logoRect.top + window.scrollY + logoRect.height + 10}px`;
    infoBox.style.left = `${logoRect.left + window.scrollX}px`;
    infoBox.classList.remove('hidden');
  }

  positionInfoBoxAtContactUs() {
    const contactUsButton = document.querySelector('.contact-us-button'); // Adjust selector as needed
    const infoBox = this.infoBoxTarget;

    // Update the info box content
    this.infoBoxTitleTarget.textContent = "Contact Us";
    this.infoBoxDescriptionTarget.textContent = "This button leads to our contact page where you can reach out to us.";

    // Positioning logic
    const buttonRect = contactUsButton.getBoundingClientRect();
    infoBox.style.top = `${buttonRect.top + window.scrollY + buttonRect.height + 10}px`;
    infoBox.style.left = `${buttonRect.left + window.scrollX}px`;
    infoBox.classList.remove('hidden');
  }

  isCurrentUserAdmin() {
    // Logic to check if current user is an admin
    return true; // Replace with your actual check
  }

  nextStep() {
    // Determine the next step and show it
    const nextStepNumber = this.currentStep + 1;
    this.showStep(nextStepNumber);
  }

  closeWizard() {
    this.infoBoxTarget.classList.add('hidden');
  }
}
