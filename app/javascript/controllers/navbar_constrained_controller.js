import { Controller } from '@hotwired/stimulus';

export default class extends Controller {
  static targets = ['mobileMenu', 'dropdown', 'dropdownTrigger', 'mobileSubmenu']

  connect() {
    this.isOpen = false
    this.activeDropdown = null
    this.hoverTimeout = null
  }

  openMenu() {
    this.isOpen = true
    this.mobileMenuTarget.classList.remove('hidden')
    document.body.style.overflow = 'hidden'
  }

  closeMenu() {
    this.isOpen = false
    this.mobileMenuTarget.classList.add('hidden')
    document.body.style.overflow = ''

    // Close all mobile submenus when closing the main menu
    this.closeMobileSubmenus()
  }

  toggle() {
    if (this.isOpen) {
      this.closeMenu()
    } else {
      this.openMenu()
    }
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
    const dropdown = trigger.querySelector('[data-navbar-constrained-target="dropdown"]')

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

  // Toggle mobile submenu
  toggleMobileSubmenu(event) {
    const button = event.currentTarget
    let arrow = button.querySelector('svg')

    // If no SVG found in current button, look for it in sibling button (arrow button)
    if (!arrow) {
      const parentDiv = button.parentElement
      const arrowButton = parentDiv.querySelector('button[type="button"]:not(:first-child)')
      if (arrowButton) {
        arrow = arrowButton.querySelector('svg')
      }
    }

    // The submenu is the next sibling of the parent div (button's parent)
    const parentDiv = button.parentElement
    const submenu = parentDiv.nextElementSibling

    if (submenu && submenu.classList.contains('hidden')) {
      // Show submenu
      submenu.classList.remove('hidden')
      if (arrow) arrow.style.transform = 'rotate(180deg)'
    } else if (submenu) {
      // Hide submenu
      submenu.classList.add('hidden')
      if (arrow) arrow.style.transform = 'rotate(0deg)'
    }
  }

  // Close all mobile submenus
  closeMobileSubmenus() {
    this.mobileSubmenuTargets.forEach(submenu => {
      submenu.classList.add('hidden')
      // Find the corresponding button and reset arrow
      const parentDiv = submenu.previousElementSibling
      if (parentDiv) {
        const button = parentDiv.querySelector('button')
        if (button) {
          const arrow = button.querySelector('svg')
          if (arrow) {
            arrow.style.transform = 'rotate(0deg)'
          }
        }
      }
    })
  }
}
