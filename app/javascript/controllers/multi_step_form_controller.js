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
  static targets = ["step", "progressiveRevealNext", "spinner"]
  static values = { 
    showCompletedStepsNavigation: {
      type: Boolean, default: false
    },
    showCompletedSteps: { 
      type: Boolean, default: false 
    },
    saveToFormResults: {
      type: Boolean, default: false
    },
    asyncValidations: {
      type: Object, default: {}
    },
    validations: {
      type: Object, default: {}
    },
    formConfig: {
      type: Object, default: {}
    },
    objectType: String,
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

  async next() {
    event.preventDefault();

    let currentIndex = this.stepTargets.findIndex(el => el.classList.contains("active"));
    let currentStepConfig = this.getStepConfig(currentIndex);
    const stepIsValid = await this.validateStep(this.stepTargets[currentIndex], currentStepConfig);
    if (stepIsValid) {
      let stepConfig = this.getStepConfig(currentIndex);
      if (stepConfig.save_on_step_completion) {
        this.saveStepData(currentIndex);
      }
      let nextIndex = this.findNextValidStepIndex(currentIndex + 1);
      if (nextIndex !== -1) {
        if (currentIndex < this.stepTargets.length - 1) {
          if (this.showCompletedStepsValue) {
            // Mark current step as completed
            this.stepTargets[currentIndex].classList.add("completed");
          }
          this.showStep(nextIndex);
        }
      }
    }
  }

  saveStepData(stepIndex) {
    const formData = new FormData(this.element);
    formData.append('current_step', stepIndex);
    formData.append('session_id', this.sessionIdValue);
    this.saveToFormResults(formData);
  }

  previous() {
    event.preventDefault();

    let currentIndex = this.stepTargets.findIndex(el => el.classList.contains("active"));
    if (currentIndex > 0) {
      this.showStep(currentIndex - 1);
    }
  }

  async validateStep(stepElement, stepConfig) {
    const formValues = this.extractFieldValues(stepElement);
    const stepValidations = this.extractStepValidations(stepElement);
  
    // Perform synchronous validation first
    const syncErrors = this.performSyncValidation(formValues, stepValidations);
    this.updateValidationUI(stepElement, syncErrors); // Update UI for sync validation
    if (syncErrors) {
      this.displayErrors(stepElement, syncErrors);
      return false;
    }
  
    // Perform async validation if applicable
    const asyncErrors = await this.performAsyncValidation(stepElement);
    this.displayErrors(stepElement, asyncErrors);
  
    // Update UI based on validation results
    this.updateValidationUI(stepElement, asyncErrors);
  
    // Return true if no errors, false otherwise
    return Object.keys(asyncErrors).length === 0;
  }
  
  extractFieldValues(stepElement) {
    const formValues = {};
    stepElement.querySelectorAll("input, select, textarea").forEach(field => {
      formValues[field.name] = field.value;
    });
    return formValues;
  }
  
  extractStepValidations(stepElement) {
    const stepValidations = {};
    stepElement.querySelectorAll("input, select, textarea").forEach(field => {
      if (this.validationsValue[field.name]) {
        stepValidations[field.name] = this.validationsValue[field.name];
      }
    });
    return stepValidations;
  }
  
  performSyncValidation(formValues, stepValidations) {
    return validate(formValues, stepValidations, { fullMessages: false });
  }
  
  async performAsyncValidation(stepElement) {
    let errors = {};
    const asyncValidationFields = this.getStepAsyncValidationFields(stepElement);
    for (const field of asyncValidationFields) {
      const isValid = await this.validateFieldAsync(field);
      if (!isValid) {
        errors[field.name] = [this.getAsyncValidationForField(field).message[this.currentLocaleValue]];
      }
    }
    return errors;
  }
  
  updateValidationUI(stepElement, errors) {
    stepElement.querySelectorAll("input, select, textarea").forEach(field => {
      const checkmark = field.parentElement.parentElement.querySelector('[data-multi-step-form-target="checkmark"]');
      const cross = field.parentElement.parentElement.querySelector('[data-multi-step-form-target="cross"]');
      // Check if there are no errors for this field or if errors is undefined
      const fieldHasNoErrors = !errors || !errors[field.name];

      if (fieldHasNoErrors) {
        if (checkmark) checkmark.classList.remove('hidden');
        if (cross) cross.classList.add('hidden');
        field.classList.add('success');
      } else {
        if (checkmark) checkmark.classList.add('hidden');
        if (cross) cross.classList.remove('hidden');
        field.classList.remove('success');
      }
    });
  }

  async validateFieldAsync(field) {
    const asyncValidation = this.getAsyncValidationForField(field)
    const container = field.closest('.grid');

    // Find the spinner and checkmark elements related to this field
    // They are now direct siblings of the input field
    const spinner = field.parentElement.nextElementSibling; // Assuming spinner is right after the input
    const checkmark = spinner.nextElementSibling; // Assuming checkmark is right after the spinner


    // Show spinner and hide checkmark
    spinner.classList.remove('hidden');

    checkmark.classList.add('hidden');


    const response = await fetch(`${asyncValidation.endpoint}?${field.name}=${encodeURIComponent(field.value)}`);
    const data = await response.json();
    // Hide spinner
    spinner.classList.add('hidden');

    if (data.isValid) {
      checkmark.classList.remove('hidden');
    }

    return data.isValid;
  }

  getAsyncValidationForField(field) {
    const asyncValidations = this.asyncValidationsValue;
    return asyncValidations[field.name];
  }

  getFieldName(name) {
    if (this.objectTypeValue === undefined) {
       return `[data[${name}]]`
    } else {
      return `${this.objectTypeValue}[${name}]`
    }
  }

  // retrieves the fields for the current step that have async validations
  getStepAsyncValidationFields(stepElement) {
    const asyncFields = [];
    const asyncValidations = this.asyncValidationsValue;
  
    // Iterate over each key in the asyncValidations object
    for (const fieldName in asyncValidations) {
      if (asyncValidations.hasOwnProperty(fieldName)) {
        // Find the field within the stepElement with the matching name
        const field = stepElement.querySelector(`[name="${fieldName}"]`);
  
        // If the field is found and it's within the current step, add it to the list
        if (field) {
          asyncFields.push(field);
        }
      }
    }
  
    return asyncFields;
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
  
    // Update UI based on validation results
    this.updateValidationUI(this.element, errors);
  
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
        // Append form_result_id to the form
        this.appendHiddenInput(this.element, 'form_result_id', this.formResultId);
      }

      // If validation passes, submit the form
      this.element.submit();
    } else {
      // If validation fails, do not submit the form
      // You can add additional logic here if needed, such as displaying a message
    }
  }

  appendHiddenInput(form, name, value) {
    const hiddenInput = document.createElement('input');
    hiddenInput.setAttribute('type', 'hidden');
    hiddenInput.setAttribute('name', name);
    hiddenInput.setAttribute('value', value);
    form.appendChild(hiddenInput);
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
      if (!response.ok) {
        throw new Error(`HTTP error! Status: ${response.status}`);
      }
      return response.json(); // Parse the response body to JSON
    }).then(data => {
      this.formResultId = data.form_result_id; // Set the formResultId from the parsed JSON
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
        // map other error[key] and retrieve english version

        errorMessage.textContent = errors[key].map(errorKey => 
          errorKey[this.currentLocaleValue] || errorKey
        ).join(', ');

        // Append the error message div to the parent container of the input element
        parentDiv.appendChild(errorMessage);

        // Add an 'error' class to the input element for styling purposes.
        // This could be used to change the border color, background, etc., to indicate an error.
        inputElement.classList.add('error');
      });
    }
  }
  getStepConfig(index) {
    const stepConfig = this.formConfigValue.steps[index];
    return stepConfig || {};
  }


  updateNavigation(activeIndex) {
    const navLinks = document.querySelectorAll('nav[aria-label="Progress"] a');
    navLinks.forEach((link, index) => {
      let isCurrentStep = activeIndex === index;
      let isCompletedStep = index < activeIndex;
      link.classList.remove("active");
      if (isCompletedStep && this.showCompletedStepsNavigationValue) {
        link.classList.add("completed");
      }
      if (isCurrentStep) {
        link.classList.add("active");
      }
    });
  }

  findNextValidStepIndex(startIndex) {
    const formData = new FormData(this.element);
    const formValues = Object.fromEntries(formData.entries());
  
    for (let i = startIndex; i < this.stepTargets.length; i++) {
      let stepConfig = this.getStepConfig(i);
      if (this.evaluateCondition(stepConfig.conditions, formValues)) {
        return i;
      }
    }
    return -1; // Return -1 if no valid next step is found
  }

  evaluateCondition(condition, formData) {
    if (!condition) return true; // No condition means always true
  
    if (condition.field) {
      // Simple condition
      return formData[condition.field] === condition.value;
    } else if (condition.operator && condition.rules) {
      // Complex condition with nested rules
      if (condition.operator === 'and') {
        return condition.rules.every(rule => evaluateCondition(rule, formData));
      } else if (condition.operator === 'or') {
        return condition.rules.some(rule => evaluateCondition(rule, formData));
      }
    }
  
    return false; // Default to false for unrecognized conditions
  }
  
}
