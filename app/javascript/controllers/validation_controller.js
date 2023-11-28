// validation_controller.js
import { Controller } from "@hotwired/stimulus";
import validate from "validate.js";

export default class extends Controller {
  static values = { constraints: Object }

  validateCurrentStep(stepElement) {
    const formData = new FormData(this.element);
    const formValues = {};
    // Only include fields from the current step in the formValues
    stepElement.querySelectorAll("input, select, textarea").forEach(field => {
      if (field.name) {
        formValues[field.name] = field.value;
      }
    });

    const errors = validate(formValues, this.constraintsValue);
    this.displayErrors(stepElement, errors);
    return !errors;
  }

  displayErrors(errors) {
    // Clear previous errors
    this.element.querySelectorAll('.error-message').forEach(el => el.remove());
    this.element.querySelectorAll('.error').forEach(el => el.classList.remove('error'));

    if (errors) {
      Object.keys(errors).forEach(key => {
        const inputElement = this.element.querySelector(`[name="${key}"]`);
        const parentDiv = inputElement.parentElement;
        const errorMessage = document.createElement('div');
        errorMessage.classList.add('error-message');
        errorMessage.textContent = errors[key].join(", ");
        parentDiv.appendChild(errorMessage);
        inputElement.classList.add('error');
      });
    }
  }
}
