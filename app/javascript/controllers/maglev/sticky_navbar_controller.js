import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["navbar"]
  static values = {
    enabled: Boolean,
    offset: { type: Number, default: 0 }
  }

  connect() {
    if (this.enabledValue) {
      this.originalPosition = null
      this.isSticky = false
      this.navbarHeight = 0
      this.placeholder = null

      // Bind the scroll handler to maintain context
      this.handleScroll = this.handleScroll.bind(this)

      // Initialize on next frame to ensure DOM is ready
      requestAnimationFrame(() => {
        this.initialize()
      })
    }
  }

  disconnect() {
    if (this.enabledValue) {
      this.cleanup()
    }
  }

  initialize() {
    if (!this.hasNavbarTarget) return

    // Clean up any existing placeholders from previous instances
    this.cleanupExistingPlaceholders()

    // Store original position and styles
    this.originalPosition = {
      position: getComputedStyle(this.navbarTarget).position,
      top: getComputedStyle(this.navbarTarget).top,
      left: getComputedStyle(this.navbarTarget).left,
      right: getComputedStyle(this.navbarTarget).right,
      width: getComputedStyle(this.navbarTarget).width,
      zIndex: getComputedStyle(this.navbarTarget).zIndex
    }

    // Get navbar height
    this.navbarHeight = this.navbarTarget.offsetHeight

    // Get the initial offset from top of page
    this.stickyOffset = this.navbarTarget.offsetTop + this.offsetValue

    // Add scroll listener
    window.addEventListener('scroll', this.handleScroll, { passive: true })
    window.addEventListener('resize', this.handleResize.bind(this), { passive: true })

    // Check initial state
    this.handleScroll()
  }

  cleanup() {
    // Remove event listeners
    window.removeEventListener('scroll', this.handleScroll)
    window.removeEventListener('resize', this.handleResize.bind(this))

    // Reset navbar to original state
    if (this.isSticky) {
      this.makeNotSticky()
    }

    // Remove placeholder if it exists
    if (this.placeholder && this.placeholder.parentNode) {
      this.placeholder.parentNode.removeChild(this.placeholder)
    }
  }

  handleScroll() {
    if (!this.hasNavbarTarget) return

    const scrollTop = window.pageYOffset || document.documentElement.scrollTop

    if (scrollTop >= this.stickyOffset && !this.isSticky) {
      this.makeSticky()
    } else if (scrollTop < this.stickyOffset && this.isSticky) {
      this.makeNotSticky()
    }
  }

  handleResize() {
    if (!this.hasNavbarTarget) return

    // Get the new navbar height after resize
    const newNavbarHeight = this.navbarTarget.offsetHeight

    // Update placeholder height if it exists and height has changed
    if (this.placeholder && newNavbarHeight !== this.navbarHeight) {
      this.placeholder.style.height = newNavbarHeight + 'px'
      this.navbarHeight = newNavbarHeight
    }

    if (this.isSticky) {
      // Update width when window resizes
      this.navbarTarget.style.width = this.getNavbarWidth()
    }
  }

  makeSticky() {
    if (!this.hasNavbarTarget || this.isSticky) return

    // Create placeholder to maintain layout
    this.createPlaceholder()

    // Apply sticky styles
    this.navbarTarget.style.position = 'fixed'
    this.navbarTarget.style.top = this.offsetValue + 'px'
    this.navbarTarget.style.left = '0'
    this.navbarTarget.style.right = '0'
    this.navbarTarget.style.width = this.getNavbarWidth()
    this.navbarTarget.style.zIndex = '50'

    // Add sticky class for additional styling if needed
    this.navbarTarget.classList.add('navbar-sticky')

    this.isSticky = true

    // Dispatch custom event
    this.dispatch('sticky', { detail: { isSticky: true } })
  }

  makeNotSticky() {
    if (!this.hasNavbarTarget || !this.isSticky) return

    // Restore original styles
    this.navbarTarget.style.position = this.originalPosition.position
    this.navbarTarget.style.top = this.originalPosition.top
    this.navbarTarget.style.left = this.originalPosition.left
    this.navbarTarget.style.right = this.originalPosition.right
    this.navbarTarget.style.width = this.originalPosition.width
    this.navbarTarget.style.zIndex = this.originalPosition.zIndex

    // Remove sticky class
    this.navbarTarget.classList.remove('navbar-sticky')

    // Remove placeholder
    this.removePlaceholder()

    this.isSticky = false

    // Dispatch custom event
    this.dispatch('sticky', { detail: { isSticky: false } })
  }

  createPlaceholder() {
    // Check if we already have a placeholder reference
    if (this.placeholder) return

    // Also check if there's already a placeholder in the DOM (cleanup from previous instance)
    const existingPlaceholder = this.navbarTarget.parentNode.querySelector('.navbar-sticky-placeholder')
    if (existingPlaceholder) {
      this.placeholder = existingPlaceholder
      // Update height in case navbar size changed
      this.placeholder.style.height = this.navbarHeight + 'px'
      return
    }

    this.placeholder = document.createElement('div')
    this.placeholder.style.height = this.navbarHeight + 'px'
    this.placeholder.style.width = '100%'
    this.placeholder.classList.add('navbar-sticky-placeholder')

    // Insert placeholder before navbar
    this.navbarTarget.parentNode.insertBefore(this.placeholder, this.navbarTarget)
  }

  removePlaceholder() {
    if (this.placeholder && this.placeholder.parentNode) {
      this.placeholder.parentNode.removeChild(this.placeholder)
      this.placeholder = null
    }
  }

  getNavbarWidth() {
    // Get the full width of the viewport
    return '100%'
  }

  cleanupExistingPlaceholders() {
    // Remove any existing placeholders that might be left over from previous instances
    const existingPlaceholders = this.navbarTarget.parentNode.querySelectorAll('.navbar-sticky-placeholder')
    existingPlaceholders.forEach(placeholder => {
      if (placeholder.parentNode) {
        placeholder.parentNode.removeChild(placeholder)
      }
    })
  }

  // Value change callbacks
  enabledValueChanged() {
    if (this.enabledValue) {
      this.initialize()
    } else {
      this.cleanup()
    }
  }

  offsetValueChanged() {
    if (this.enabledValue) {
      // Recalculate sticky offset
      this.stickyOffset = this.navbarTarget.offsetTop + this.offsetValue
      this.handleScroll()
    }
  }
}
