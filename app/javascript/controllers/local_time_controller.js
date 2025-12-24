import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  connect() {
    const utcTime = this.element.dataset.utcTime
    if (!utcTime) return

    const format = this.element.dataset.format || 'default'
    const date = new Date(utcTime)
    
    this.element.textContent = this.formatDate(date, format)
  }

  formatDate(date, format) {
    const locale = document.documentElement.lang || 'en'
    
    switch(format) {
      case 'datetime':
        return date.toLocaleString(locale, {
          year: 'numeric',
          month: 'short',
          day: 'numeric',
          hour: '2-digit',
          minute: '2-digit'
        })
      case 'date':
        return date.toLocaleDateString(locale, {
          year: 'numeric',
          month: 'short',
          day: 'numeric'
        })
      case 'time':
        return date.toLocaleTimeString(locale, {
          hour: '2-digit',
          minute: '2-digit'
        })
      default:
        return date.toLocaleString(locale)
    }
  }
}

