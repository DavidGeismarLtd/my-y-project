// app/javascript/controllers/nested_form_controller.js
import NestedForm from 'stimulus-rails-nested-form/dist/stimulus-rails-nested-form.umd.js'

export default class extends NestedForm {
  static targets = ["productSelect", "template", "target", "wrapper", "addButton"]

  connect() {
    super.connect();
    this.products = JSON.parse(this.element.dataset.products);
    this.updateProductOptions();
  }

  add(event) {
    super.add(event);
    this.updateProductOptions();
  }

  remove(event) {
    const selectElement = event.target.closest(".nested-form-wrapper").querySelector("select");
    const removedValue = selectElement ? selectElement.value : null;

    super.remove(event);
    if (removedValue) {
      this.reintegrateOption(removedValue);
    }
    this.updateProductOptions();
  }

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

  updateProductOptions() {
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

      options.forEach(option => {
        if (!selectedProductIds.includes(option.value) || option.value === currentSelectedValue) {
          select.add(option);  // Add back options that are not selected or are the currently selected value
        }
      });

      // If the current selected value has been removed, reset the value
      if (!Array.from(select.options).map(option => option.value).includes(currentSelectedValue)) {
        select.value = '';
      }
    });

    // Disable the add button if no options are available
    const allOptionsCount = this.productSelectTargets.map(select => select.options.length).reduce((a, b) => a + b, 0);
    if (allOptionsCount <= this.productSelectTargets.length) {
      this.addButtonTarget.disabled = true;
    } else {
      this.addButtonTarget.disabled = false;
    }
  }
}
