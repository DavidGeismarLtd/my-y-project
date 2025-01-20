document.addEventListener('DOMContentLoaded', () => {
    const initializeInputColor = () => {
        const inputsColor = document.querySelectorAll('input[type="color"]')
        if (!inputsColor || inputsColor.length < 1) return
        inputsColor.forEach((element) => {
            const parent = element.parentElement
            element.addEventListener('change', (event) => {
                event.target.value = event.target.value
                parent.querySelector('.value').textContent = event.target.value
            })
        })
    }

    initializeInputColor()
})