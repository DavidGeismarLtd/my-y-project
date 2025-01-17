document.addEventListener('DOMContentLoaded', () => {
    const buildColorInfosTemplate = (value) => {
        return `
            <div class="color-infos">
                <p class="type">HEX</p>
                <p class="value">${value}</p>
            </div>
        `
    }

    const initializeInputColor = () => {
        const inputsColor = document.querySelectorAll('input[type="color"]')
        if (!inputsColor || inputsColor.length < 1) return
        inputsColor.forEach((element) => {
            const parent = element.parentElement
            const colorInfosTemplate = buildColorInfosTemplate(element.value)
            const colorInfosTemplateEl = document.createElement('div')
            colorInfosTemplateEl.innerHTML = colorInfosTemplate
            const colorInfosEl = colorInfosTemplateEl.firstElementChild
            parent.insertAdjacentElement('beforeend', colorInfosEl)
            element.addEventListener('change', (event) => {
                event.target.value = event.target.value
                colorInfosEl.querySelector('.value').textContent = event.target.value
            })
        })
    }

    initializeInputColor()
})