// app/javascript/controllers/product_multiselect_controller.js
import { Controller } from "@hotwired/stimulus";
import '@selectize/selectize/dist/js/selectize.min.js'
import '@selectize/selectize/dist/css/selectize.css'

export default class extends Controller {
  static targets = ["productMultiselect"];

  connect() {
    // Parse the product data from the dataset
    this.products = JSON.parse(this.element.dataset.products);

    // Initialize multiselect if present
    if (this.hasProductMultiselectTarget) {
      this.initializeMultiselect();
    }

    // Initialize line items after a delay to ensure everything is ready
    setTimeout(() => {
      this.initializeLineItems();
    }, 300);
  }

  // Initialize multiselect functionality with Selectize
  initializeMultiselect() {
    if (this.hasProductMultiselectTarget) {
      // Initialize Selectize on the multiselect element
      this.selectizeInstance = $(this.productMultiselectTarget).selectize({
        plugins: ['remove_button'],
        placeholder: 'Select products...',
        onChange: (values) => {
          this.handleMultiselectChange(values);
        }
      })[0].selectize;
    }
  }

  initializeLineItems() {
    // if product_id in url params
    const urlParams = new URLSearchParams(window.location.search);
    const productId = urlParams.get('product_id');

    if (productId) {
      // Wait for Selectize to be fully initialized before preselecting
      setTimeout(() => {
        this.preselectProduct(productId);
      }, 500);
    }
  }

  // Preselect a product from URL parameter
  preselectProduct(productId) {
    // Find the product data
    const product = this.products.find(p => p.id.toString() === productId);

    if (!product) {
      return;
    }

    // Add to Selectize selection
    if (this.selectizeInstance) {
      this.selectizeInstance.addItem(productId);
    }
  }

  // Handle multiselect changes
  handleMultiselectChange(selectedProductIds) {
    // Convert to array if it's a string
    const productIds = Array.isArray(selectedProductIds) ? selectedProductIds : [selectedProductIds].filter(Boolean);

    // Update hidden fields for form submission
    this.updateHiddenProductFields(productIds);
  }

  // Update hidden fields for form submission
  updateHiddenProductFields(selectedProductIds) {
    // Remove existing hidden product fields
    const existingFields = this.element.querySelectorAll('input[name^="registration_request[line_items_attributes]"]');
    existingFields.forEach(field => field.remove());

    // Create new hidden fields for each selected product using Rails nested attributes format
    selectedProductIds.forEach((productId, index) => {
      if (productId) { // Skip empty values
        // Product ID field
        const productField = document.createElement('input');
        productField.type = 'hidden';
        productField.name = `registration_request[line_items_attributes][${index}][product_id]`;
        productField.value = productId;
        this.element.appendChild(productField);

        // Quantity field (default to 1 for multiselect)
        const quantityField = document.createElement('input');
        quantityField.type = 'hidden';
        quantityField.name = `registration_request[line_items_attributes][${index}][quantity]`;
        quantityField.value = 1;
        this.element.appendChild(quantityField);
      }
    });
  }
}
