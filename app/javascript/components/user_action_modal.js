const userActionModal = ({title, description, cancel, validate}) => {
    return new Promise((resolve) => {
        const modal = document.createElement('div')
        modal.className = 'user-action-modal'
        const modalHeader = document.createElement('div')
        modalHeader.className = 'header'
        const modalContent = document.createElement('div')
        modalContent.className = 'content'
        const modalFooter = document.createElement('div')
        modalFooter.className = 'footer'
        const modalTitle = document.createElement('h2')
        const modalClose = document.createElement('div')
        modalClose.className = 'close'
        modalClose.innerHTML = '<i class="fa-solid fa-xmark"></i>'
        const modalDescription = document.createElement('p')
        const modalCancelButton = document.createElement('button')
        modalCancelButton.className = 'ghost'
        const modalValidateButton = document.createElement('button')

        modalTitle.textContent = title
        modalDescription.textContent = description
        modalCancelButton.textContent = cancel
        modalValidateButton.textContent = validate

        modalHeader.appendChild(modalTitle)
        modalHeader.appendChild(modalClose)
        modalContent.appendChild(modalDescription)
        modalFooter.appendChild(modalCancelButton)
        modalFooter.appendChild(modalValidateButton)

        modal.appendChild(modalHeader)
        modal.appendChild(modalContent)
        modal.appendChild(modalFooter)

        modal.classList.add('enter-user-action-modal')
        document.body.appendChild(modal)

        const closeModal = () => {
            modal.classList.add('closed')
            setTimeout(() => {
              document.body.removeChild(modal)
            }, 500)
        }

        modalClose.addEventListener('click', () => {
            closeModal()
            resolve(false)
        })

        modalCancelButton.addEventListener('click', () => {
            closeModal()
            resolve(false)
        })

        modalValidateButton.addEventListener('click', () => {
            closeModal()
            resolve(true)
        })
    })
}

window.userActionModal = userActionModal