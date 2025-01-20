document.addEventListener('DOMContentLoaded', () => {
    const initializeClearInput = () => {
        const inputsWithClearIncon = document.querySelectorAll('input:has(+ .clear)')
        if (!inputsWithClearIncon || inputsWithClearIncon.length < 1) return
        inputsWithClearIncon.forEach((input) => {
            const parent = input.parentElement
            const clearIcon = parent.querySelector('.clear')
            clearIcon.addEventListener('click', () => {
                input.value = ''
                input.focus()
            })
        })
    }

    initializeClearInput()
})