// app/javascript/controllers/line_items_controller.js
import NestedForm from 'stimulus-rails-nested-form/dist/stimulus-rails-nested-form.umd.js';

export default class extends NestedForm {
  // Define the targets used in the controller
  static targets = ["productSelect", "template", "target", "wrapper", "addButton"];


  // Connect method called when the controller is instantiated
  connect() {
    super.connect();
    // Parse the product data from the dataset
    this.products = JSON.parse(this.element.dataset.products);
    this.updateProductOptions();
    // Initialize event listeners on the product selects
    this.productSelectTargets.forEach(select => {
      select.addEventListener('change', this.checkAddButtonState.bind(this));
    });
    // Initially check the state of the add button
    this.checkAddButtonState();
  }

  // Override the add method to update product options after adding a new item
  add(event) {
    // Prevent adding a new item if the add button is disabled
    if (this.addButtonTarget.classList.contains("disabled")) {
      event.preventDefault();
      return;
    }

    super.add(event);
    this.updateProductOptions();
    // Re-add the event listener for the new select
    const newSelect = this.productSelectTargets[this.productSelectTargets.length - 1];
    newSelect.addEventListener('change', this.checkAddButtonState.bind(this));
    this.addButtonTarget.classList.add("disabled");
  }

  // Override the remove method to reintegrate removed options and update product options
  remove(event) {
    // Get the select element and its value from the removed item
    const selectElement = event.target.closest(".nested-form-wrapper").querySelector("select");
    const removedValue = selectElement ? selectElement.value : null;

    super.remove(event);
    // Reintegrate the removed option back to other selects
    if (removedValue) {
      this.reintegrateOption(removedValue);
    }
    this.updateProductOptions();
    this.checkAddButtonState();
  }

  // Method to reintegrate removed options back into the other selects
  reintegrateOption(value) {
    this.productSelectTargets.forEach(select => {
      if (!Array.from(select.options).map(option => option.value).includes(value)) {
        const product = this.products.find(product => product.id.toString() === value);
        if (product) {
          const newOption = document.createElement("option");
          newOption.value = product.id;
          newOption.text = product.yunoo_title;
          select.add(newOption);
        }
      }
    });
  }

  // Method to update product options in all selects
  updateProductOptions() {
    if (this.productSelectTargets.length === 0) return; // Return early if there are no product selects

    // Get the IDs of all selected products
    const selectedProductIds = Array.from(this.productSelectTargets).map(select => select.value).filter(id => id);

    this.productSelectTargets.forEach(select => {
      const currentSelectedValue = select.value;
      const options = this.products.map(product => {
        const option = document.createElement("option");
        option.value = product.id;
        option.text = product.yunoo_title;
        return option;
      });

      select.innerHTML = '';  // Clear all existing options

      // Add a blank option
      const blankOption = document.createElement("option");
      blankOption.value = "";
      blankOption.text = "";
      select.add(blankOption);

      // Add back options that are not selected or are the currently selected value
      options.forEach(option => {
        if (!selectedProductIds.includes(option.value) || option.value === currentSelectedValue) {
          select.add(option);
        }
      });

      // Restore the previously selected value
      select.value = currentSelectedValue;
    });

    // Check the state of the add button
    this.checkAddButtonState();
  }

  // Method to check the state of the add button
  checkAddButtonState() {
    // return if no productSelectTargets
    if (this.productSelectTargets.length === 0) return;
    // Check if all selects have a selected value (not blank)
    const selection = this.productSelectTargets.every(select => select.value !== "");

    // Disable the add button if all selects have a selected value or if no options are available
    const allOptionsCount = this.products.length // exclude blank options

    if (allOptionsCount <= this.productSelectTargets.length || !selection) {
      this.addButtonTarget.classList.add("disabled");
    } else {
      this.addButtonTarget.classList.remove("disabled");
    }
  }
}
