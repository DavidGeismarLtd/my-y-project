// app/javascript/controllers/product_selector_controller.js
import { Controller } from "@hotwired/stimulus";
import '@selectize/selectize/dist/js/selectize.min.js'
import '@selectize/selectize/dist/css/selectize.css'

export default class extends Controller {
  static targets = ["productSelector", "selectedProductsContainer"];

  connect() {
    // Parse the product data from the dataset
    this.products = JSON.parse(this.element.dataset.products);
    this.removeText = this.element.dataset.removeText || 'Remove';
    this.selectedProducts = new Map(); // Track selected products with quantities

    // Initialize product selector if present
    if (this.hasProductSelectorTarget) {
      this.initializeProductSelector();
    }

    // Initialize line items after a delay to ensure everything is ready
    setTimeout(() => {
      this.initializeLineItems();
    }, 300);
  }

  // Initialize product selector functionality with Selectize
  initializeProductSelector() {
    if (this.hasProductSelectorTarget) {
      // Flag to prevent onChange during initialization
      this.isInitializing = true;

      // Initialize Selectize on the product selector
      this.selectizeInstance = $(this.productSelectorTarget).selectize({
        placeholder: 'Select a product...',
        searchField: ['text'],
        onChange: (value) => {
          // Only handle selection if not during initialization
          if (value && !this.isInitializing) {
            this.handleProductSelection(value);
          }
        }
      })[0].selectize;

      // Clear any initial selection and reset the flag
      setTimeout(() => {
        this.selectizeInstance.clear();
        this.isInitializing = false;
      }, 100);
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
      }, 500); // Increased timeout
    }
  }

  // Preselect a product from URL parameter
  preselectProduct(productId) {
    // Find the product data
    const product = this.products.find(p => p.id.toString() === productId);

    if (!product) {
      return;
    }

    // Check if product is already selected (shouldn't happen on page load, but just in case)
    if (this.selectedProducts.has(productId)) {
      return;
    }

    // Add to selected products with default quantity of 1
    this.selectedProducts.set(productId, { product: product, quantity: 1 });

    // Create product card
    this.createProductCard(productId, product);

    // Remove the preselected product from Selectize options
    if (this.selectizeInstance) {
      this.selectizeInstance.removeOption(productId);
    }

    // Update form data
    this.updateFormData();
  }

  // Handle product selection from dropdown
  handleProductSelection(productId) {
    if (!productId) return;

    // Check if product is already selected
    if (this.selectedProducts.has(productId)) {
      alert('This product is already selected');
      if (this.selectizeInstance) {
        this.selectizeInstance.clear();
      }
      return;
    }

    // Find the product data
    const product = this.products.find(p => p.id.toString() === productId);

    if (!product) {
      return;
    }

    // Add to selected products with default quantity of 1
    this.selectedProducts.set(productId, { product: product, quantity: 1 });

    // Create product card
    this.createProductCard(productId, product);

    // Remove the selected product from Selectize options
    if (this.selectizeInstance) {
      this.selectizeInstance.removeOption(productId);
      this.selectizeInstance.clear();
      this.refreshSelectizeState();
    }

    // Update form data
    this.updateFormData();
  }

  // Create a product card with quantity input
  createProductCard(productId, product) {
    const cardHtml = `
      <div class="border border-gray-200 rounded-lg p-4 mb-4 bg-white shadow-sm" data-product-id="${productId}">
        <div class="flex items-center justify-between">
          <div class="flex-1">
            <h3 class="text-sm font-medium text-gray-900">${product.yunoo_title}</h3>
          </div>
          <div class="flex items-center space-x-4">
            <div class="flex items-center space-x-2">
              <label class="text-sm text-gray-600">Quantity:</label>
              <input
                type="number"
                min="1"
                value="1"
                class="w-20 px-2 py-1 border border-gray-300 rounded text-sm"
                data-product-id="${productId}"
                data-action="change->product-selector#updateQuantity"
              />
            </div>
            <button
              type="button"
              class="text-red-600 hover:text-red-800 text-sm font-medium"
              data-action="click->product-selector#removeProduct"
              data-product-id="${productId}"
            >
              ${this.removeText}
            </button>
          </div>
        </div>
      </div>
    `;

    this.selectedProductsContainerTarget.insertAdjacentHTML('beforeend', cardHtml);
  }

  // Update quantity for a selected product
  updateQuantity(event) {
    const productId = event.target.dataset.productId;
    const quantity = parseInt(event.target.value) || 1;

    if (this.selectedProducts.has(productId)) {
      const productData = this.selectedProducts.get(productId);
      productData.quantity = quantity;
      this.selectedProducts.set(productId, productData);
      this.updateFormData();
    }
  }

  // Remove a selected product
  removeProduct(event) {
    const productId = event.target.dataset.productId;

    // Get product data before removing
    const productData = this.selectedProducts.get(productId);

    // Remove from selected products
    this.selectedProducts.delete(productId);

    // Remove the card from DOM
    const card = this.selectedProductsContainerTarget.querySelector(`[data-product-id="${productId}"]`);
    if (card) {
      card.remove();
    }

    // Add the product back to Selectize options
    if (this.selectizeInstance && productData) {
      this.selectizeInstance.addOption({
        value: productId,
        text: productData.product.yunoo_title
      });
    }

    // Update form data
    this.updateFormData();
  }

  // Update form data with selected products and quantities
  updateFormData() {
    // Remove existing hidden fields
    const existingFields = this.element.querySelectorAll('input[name^="registration_request[line_items_attributes]"]');
    existingFields.forEach(field => field.remove());

    // Create hidden fields for each selected product
    let index = 0;
    this.selectedProducts.forEach((data, productId) => {
      // Product ID field
      const productField = document.createElement('input');
      productField.type = 'hidden';
      productField.name = `registration_request[line_items_attributes][${index}][product_id]`;
      productField.value = productId;
      this.element.appendChild(productField);

      // Quantity field
      const quantityField = document.createElement('input');
      quantityField.type = 'hidden';
      quantityField.name = `registration_request[line_items_attributes][${index}][quantity]`;
      quantityField.value = data.quantity;
      this.element.appendChild(quantityField);

      index++;
    });
  }

  // Refresh Selectize state to properly show placeholder
  refreshSelectizeState() {
    if (!this.selectizeInstance) return;

    // Get currently selected product IDs
    const selectedProductIds = Array.from(this.selectedProducts.keys());

    // Filter out selected products from available options
    const availableOptions = this.products
      .filter(product => !selectedProductIds.includes(product.id.toString()))
      .map(product => ({
        value: product.id,
        text: product.yunoo_title
      }));

    // Destroy current instance
    this.selectizeInstance.destroy();

    // Flag to prevent onChange during recreation
    this.isRecreating = true;

    // Recreate Selectize with only available options
    this.selectizeInstance = $(this.productSelectorTarget).selectize({
      placeholder: 'Select a product...',
      searchField: ['text'],
      options: availableOptions,
      onChange: (value) => {
        if (value && !this.isRecreating) {
          this.handleProductSelection(value);
        }
      }
    })[0].selectize;

    // Clear any auto-selection and reset flag
    setTimeout(() => {
      this.selectizeInstance.clear();
      this.isRecreating = false;
    }, 10);
  }
}
