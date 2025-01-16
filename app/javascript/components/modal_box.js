document.addEventListener('DOMContentLoaded', () => {
    const initializeModals = () => {
        const modalsTriggerEls = document.querySelectorAll('[data-modal-box-trigger]')
        if (!modalsTriggerEls || modalsTriggerEls.length < 1) return
        modalsTriggerEls.forEach((element) => {
            element.addEventListener('click', (event) => {
                const modal = document.querySelector(`[data-modal-box="${element.getAttribute('data-modal-box-trigger')}"]`)
                if (!modal) return
                if (modal.classList.contains('closed')) {
                    modal.classList.remove('closed')
                } else {
                    modal.classList.add('closed')
                }
            })
        })
        document.addEventListener('click', (event) => {
            const openModals = document.querySelectorAll('[data-modal-box]:not(.closed)')
            openModals.forEach(modal => {
                if (!modal.contains(event.target) && 
                    !event.target.hasAttribute('data-modal-box-trigger') &&
                    event.target.closest('[data-modal-box-trigger]')?.getAttribute('data-modal-box-trigger') !== modal.getAttribute('data-modal-box')) {
                    modal.classList.add('closed')
                }
            })
        })
    }

    initializeModals()
})