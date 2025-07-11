import { Controller } from '@hotwired/stimulus';

export default class extends Controller {
  static targets = ['dropdown', 'dropdownTrigger']

  connect() {
    this.activeDropdown = null
    this.hoverTimeout = null
  }

  // Show dropdown on hover
  showDropdown(event) {
    // Clear any existing timeout
    if (this.hoverTimeout) {
      clearTimeout(this.hoverTimeout)
      this.hoverTimeout = null
    }

    // Hide any currently active dropdown first
    if (this.activeDropdown) {
      const activeInner = this.activeDropdown.querySelector('div')
      if (activeInner) {
        activeInner.classList.remove('opacity-100', 'translate-y-0')
        activeInner.classList.add('opacity-0', 'translate-y-1')
      }
      this.activeDropdown.classList.add('hidden')
    }

    // Find the dropdown associated with this trigger
    const trigger = event.currentTarget
    const dropdown = trigger.querySelector('[data-navbar-simple-target="dropdown"]')

    if (dropdown) {
      this.activeDropdown = dropdown
      const inner = dropdown.querySelector('div')

      // Show container immediately
      dropdown.classList.remove('hidden')

      if (inner) {
        // Animate the inner div
        inner.classList.remove('opacity-0', 'translate-y-1')
        inner.classList.add('opacity-100', 'translate-y-0')
      }
    }
  }

  // Hide dropdown with delay
  hideDropdown(event) {
    // Only set timeout if we're not moving to the dropdown itself
    this.hoverTimeout = setTimeout(() => {
      if (this.activeDropdown) {
        const inner = this.activeDropdown.querySelector('div')
        if (inner) {
          inner.classList.remove('opacity-100', 'translate-y-0')
          inner.classList.add('opacity-0', 'translate-y-1')
        }

        // Hide after animation
        setTimeout(() => {
          if (this.activeDropdown) {
            this.activeDropdown.classList.add('hidden')
            this.activeDropdown = null
          }
        }, 150)
      }
    }, 100) // Reduced delay
  }

  // Keep dropdown open when hovering over it
  keepDropdownOpen(event) {
    if (this.hoverTimeout) {
      clearTimeout(this.hoverTimeout)
      this.hoverTimeout = null
    }
  }

  // Hide all dropdowns
  hideAllDropdowns() {
    this.dropdownTargets.forEach(dropdown => {
      const inner = dropdown.querySelector('div')
      if (inner) {
        inner.classList.add('opacity-0', 'translate-y-1')
        inner.classList.remove('opacity-100', 'translate-y-0')
      }

      // Hide after animation
      setTimeout(() => {
        dropdown.classList.add('hidden')
      }, 150)
    })
    this.activeDropdown = null
  }
}
