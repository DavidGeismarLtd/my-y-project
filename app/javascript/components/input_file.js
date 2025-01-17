document.addEventListener('DOMContentLoaded', () => {
    const initializeInputFile = () => {
        const inputsFile = document.querySelectorAll('.custom-upload input[type="file"]')
        if (!inputsFile || inputsFile.length < 1) return
        inputsFile.forEach((element) => {
            const parent = element.parentElement
            element.addEventListener('change', (event) => {
                const file = event.target.files[0]
                const fileName = file.name
                parent.querySelector('.file-name').textContent = fileName
                parent.querySelector('.file-name').setAttribute('title', fileName)
            })
            if (element.files.length > 0) {
                const file = element.files[0]
                const fileName = file.name
                parent.querySelector('.file-name').textContent = fileName
                parent.querySelector('.file-name').setAttribute('title', fileName)
            }
        })
    }

    initializeInputFile()
})