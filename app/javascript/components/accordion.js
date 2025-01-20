document.addEventListener('DOMContentLoaded', () => {
    const initializeAccordions = () => {
        const accordions = document.querySelectorAll('.custom-accordion')
        if (!accordions || accordions.length < 1) return
        accordions.forEach((accordion) => {
            let animating = false
            const head = accordion.querySelector('.head')
            head.addEventListener('click', () => {
                if (animating) return
                const elements = accordion.querySelector('.elements')
                const elementsHeight = elements.scrollHeight
                if (accordion.getAttribute('aria-expanded') === 'true') {
                    animating = true
                    accordion.setAttribute('aria-expanded', 'false')
                    elements.style.height = `${elementsHeight}px`
                    setTimeout(() => {
                        elements.style.height = '0px'
                        elements.style.overflow = 'hidden'
                    }, 10)
                    setTimeout(() => {
                        animating = false
                    }, 500)
                    return
                } else {
                    animating = true
                    accordion.setAttribute('aria-expanded', 'true')
                    elements.style.height = `${elementsHeight}px`
                    setTimeout(() => {
                        elements.style.height = 'auto'
                        elements.style.overflow = 'visible'
                        animating = false
                    }, 500)
                }
                const fieldUnits = accordion.querySelectorAll('.field-unit')
                fieldUnits.forEach((fieldUnit, index) => fieldUnit.style.transitionDelay = `${(index+1) * 50}ms`)
            })
        })
    }

    initializeAccordions()
})