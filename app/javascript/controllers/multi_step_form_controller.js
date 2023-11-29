// app/javascript/controllers/multi_step_form_controller.js
import { Controller } from '@hotwired/stimulus';
import validate from "validate.js";
// what should it do ?
// - show the current step
// - hide or show the completed steps (depending on the step behavior)
// - hide or show the next button (depending on the step behavior)
// - hide or show the previous button (depending on the step behavior)
// - validate the current step
export default class extends Controller {
  static targets = ["step", "progressiveRevealNext"]
  static values = { 
    showCompletedSteps: { 
      type: Boolean, default: false 
    },
    saveToFormResults: {
      type: Boolean, default: false
    },
    validations: {
      type: Object, default: {}
    },
    formConfig: {
      type: Object, default: {}
    },
    currentLocale: String,
    sessionId: String,
  }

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
        const isCompletedStep = stepIndex < index;
  
        // Hide all steps by default
        el.classList.add("hidden");
        el.classList.remove("active");
        // always show currentStep     // add active to current step
        if (isCurrentStep) { el.classList.remove("hidden"); el.classList.add("active");}
        
        // show completed steps if showCompletedSteps is true

        if ( isCompletedStep && this.showCompletedStepsValue) { el.classList.remove("hidden");}
  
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
      let stepConfig = this.getStepConfig(currentIndex);
      if (stepConfig.save_on_step_completion) {
        this.saveStepData(currentIndex);
      }
      if (currentIndex < this.stepTargets.length - 1) {
        if (this.showCompletedStepsValue) {
          // Mark current step as completed
          this.stepTargets[currentIndex].classList.add("completed");
        }
        this.showStep(currentIndex + 1);
      }
    } else {
      // Handle validation failure
    }
  }

  saveStepData(stepIndex) {
    const formData = new FormData(this.element);
    formData.append('current_step', stepIndex);
    formData.append('session_id', this.sessionIdValue);
    debugger
    this.saveToFormResults(formData);
  }

  previous() {
    event.preventDefault();

    let currentIndex = this.stepTargets.findIndex(el => el.classList.contains("active"));
    if (currentIndex > 0) {
      this.showStep(currentIndex - 1);
    }
  }

  validateCurrentStep(stepElement) {
    const formData = new FormData(this.element);
    const formValues = {};
    // Only include fields from the current step in the formValues
    stepElement.querySelectorAll("input, select, textarea").forEach(field => {
      if (field.name) {
        formValues[field.name] = field.value;
      }
    });

    const errors = validate(formValues, this.validationsValue);
    this.displayErrors(stepElement, errors);
    return !errors;
  }

  // Method to validate the current step
  validateStep(stepElement) {
    const formData = new FormData(this.element);
    const formValues = {};
    let stepValidations = {};

    // Extracting the values of only the fields in the current step
    stepElement.querySelectorAll("input, select, textarea").forEach(field => {
      formValues[field.name] = field.value;
      if (this.validationsValue[field.name]) {
        stepValidations[field.name] = this.validationsValue[field.name];
      }
    });


    // Performing validation using validate.js with the given constraints
    const errors = validate(formValues, stepValidations, { fullMessages: false });
    this.displayErrors(stepElement, errors);

    // Return true if no errors, false otherwise
    return !errors;
  }

  // Method to localize validation messages
  // not used yet
  localizeValidationMessages(errors) {
    if (errors) {
      Object.keys(errors).forEach(key => {
        errors[key] = errors[key].map(errorKey => 
          this.validationsValue[key][errorKey][this.currentLocaleValue] || errorKey
        );
      });
    }
    return errors;
  }
  // Method to validate all steps (the entire form)
  validateAll() {
    const formData = new FormData(this.element);
    const formValues = Object.fromEntries(formData.entries());

    // Performing validation for all form fields
    const errors = validate(formValues, this.validationsValue, { fullMessages: false });
    this.displayErrors(this.element, errors);

    // Return true if no errors, false otherwise
    return !errors;
  }

    // In your multi-step-form Stimulus controller
  submitForm(event) {
    event.preventDefault(); // Prevent the form from submitting immediately

    // Perform validation on all steps
    const isValid = this.validateAll();
    if (isValid) {
      if (this.saveToFormResultsValue) {
        const formData = new FormData(this.element); 
        this.saveToFormResults(formData);
      }
      // If validation passes, submit the form
      this.element.submit();
    } else {
      // If validation fails, do not submit the form
      // You can add additional logic here if needed, such as displaying a message
    }
  }

  saveToFormResults(formData) {
    // Implement AJAX request to FormResult controller
    const csrfToken = document.querySelector("meta[name='csrf-token']").getAttribute("content");
    console.log([...formData]); // This will log the form data as an array of [key, value] pairs
    const data = { form_result: { 
        data: Object.fromEntries(formData) 
     } };

    fetch('/form_results', {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'X-CSRF-Token': csrfToken  // Add CSRF token to the request headers
        // Include CSRF token header if necessary
      },
      body: JSON.stringify(data),
      // Additional headers or configurations as necessary
    }).then(response => {
      // Handle response
    }).catch(error => {
      // Handle error
    });
  }

     // Method to display validation errors
  displayErrors(element, errors) {
    // Clear previous errors
    element.querySelectorAll('.error-message').forEach(el => el.remove());
    element.querySelectorAll('.error').forEach(el => el.classList.remove('error'));

    // Display new errors, if any
    if (errors) {
      // Iterate over each field with validation errors
      Object.keys(errors).forEach(key => {
        // Find the input element in the form that has the validation error
        // 'key' corresponds to the 'name' attribute of the input element
        const inputElement = element.querySelector(`[name="${key}"]`);

        // Get the parent container of the input element. This is where
        // we will append the error message. Typically, this is a div or a form group.
        const parentDiv = inputElement.parentElement;

        // Create a new div element to display the error message
        const errorMessage = document.createElement('div');

        // Add a class to the error message div for styling purposes
        errorMessage.classList.add('error-message');

        // Set the text content of the error message div.
        // 'errors[key]' is an array of error messages for the field.
        // We join them with a comma in case there are multiple error messages for the same field.
        errorMessage.textContent = errors[key].join(", ");

        // Append the error message div to the parent container of the input element
        parentDiv.appendChild(errorMessage);

        // Add an 'error' class to the input element for styling purposes.
        // This could be used to change the border color, background, etc., to indicate an error.
        inputElement.classList.add('error');
      });
    }
  }
  getStepConfig(index) {
    debugger
    const stepConfig = this.formConfigValue.steps[index];
    return stepConfig || {};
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
  
}
