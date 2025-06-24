import ReadMore from "stimulus-read-more"

export default class extends ReadMore {
    static targets = ["full", "content", "text", "toggleButton"]
    static values = { fullContent: String, wordLimit: Number }

    connect() {
        this.open = false
        this.type = this.element.dataset.readMoreTypeValue
        this.readMoreText = this.element.dataset.readMoreMoreTextValue
        this.readLessText = this.element.dataset.readMoreLessTextValue

        // Handle frontend HTML truncation
        if (this.type === 'html-frontend' && this.hasFullContentValue) {
            this.initializeFrontendTruncation()
            return
        }

        // Original logic for other types
        if (this.hasContentTarget && this.hasFullTarget) {
            const contentChildNumber = this.contentTarget.children.length
            const fullChild = this.fullTarget.content.children
            Array.from(fullChild).forEach((child, index) => {
                if (index < contentChildNumber) return
                child.classList.add('extra')
                child.classList.add('hidden')
                child.style.opacity = 0
                child.style.transitionDelay = `${((index - contentChildNumber) + 1) * 50}ms`
                this.contentTarget.appendChild(child)
            })
        }
        super.connect()
    }

    initializeFrontendTruncation() {
        const fullContent = this.fullContentValue
        const wordLimit = this.wordLimitValue || 50

        // Parse HTML and truncate
        const truncationResult = this.truncateHTML(fullContent, wordLimit)

        // Set initial content
        this.contentTarget.innerHTML = truncationResult.truncated
        this.truncatedContent = truncationResult.truncated
        this.fullContent = fullContent

        // Show/hide button based on truncation
        if (this.hasToggleButtonTarget) {
            if (truncationResult.isTruncated) {
                this.toggleButtonTarget.classList.remove('hidden')
                this.toggleButtonTarget.innerHTML = this.readMoreText
            } else {
                this.toggleButtonTarget.classList.add('hidden')
            }
        }
    }

    truncateHTML(htmlContent, wordLimit) {
        // Create a temporary div to parse HTML
        const tempDiv = document.createElement('div')
        tempDiv.innerHTML = htmlContent

        // Get plain text to count words
        const plainText = tempDiv.textContent || tempDiv.innerText || ''
        const words = plainText.trim().split(/\s+/).filter(word => word.length > 0)

        if (words.length <= wordLimit) {
            return { truncated: htmlContent, isTruncated: false }
        }

        // Truncate by traversing DOM nodes and counting words
        const truncatedDiv = document.createElement('div')
        let wordCount = 0
        let isTruncated = false

        const traverseAndTruncate = (sourceNode, targetNode) => {
            for (let child of sourceNode.childNodes) {
                if (wordCount >= wordLimit) {
                    isTruncated = true
                    break
                }

                if (child.nodeType === Node.TEXT_NODE) {
                    const text = child.textContent
                    const wordsInText = text.trim().split(/\s+/).filter(word => word.length > 0)
                    const remainingWords = wordLimit - wordCount

                    if (wordsInText.length <= remainingWords) {
                        targetNode.appendChild(child.cloneNode(true))
                        wordCount += wordsInText.length
                    } else {
                        // Truncate this text node
                        const truncatedWords = wordsInText.slice(0, remainingWords)
                        const truncatedText = truncatedWords.join(' ') + '...'
                        const textNode = document.createTextNode(truncatedText)
                        targetNode.appendChild(textNode)
                        wordCount = wordLimit
                        isTruncated = true
                        break
                    }
                } else if (child.nodeType === Node.ELEMENT_NODE) {
                    const newElement = child.cloneNode(false) // Clone without children
                    targetNode.appendChild(newElement)
                    traverseAndTruncate(child, newElement)
                }
            }
        }

        traverseAndTruncate(tempDiv, truncatedDiv)

        return {
            truncated: truncatedDiv.innerHTML,
            isTruncated: true
        }
    }

    totalHeight(items) {
        let totalSubItemHeight = 0
        Array.from(items).forEach(subItem => {
            const style = window.getComputedStyle(subItem)
            const height = subItem.offsetHeight
            const marginTop = parseFloat(style.marginTop)
            const marginBottom = parseFloat(style.marginBottom)
            totalSubItemHeight += height + marginTop + marginBottom
        })
        return totalSubItemHeight
    }

    toggle(event) {
        if (this.type === 'html-frontend') {
            this.toggleFrontendTruncation(event)
            return
        }

        if (this.open === false) {
            this.show(event)
        } else {
            this.hide(event)
        }
    }

    toggleFrontendTruncation(event) {
        if (!this.open) {
            // Show full content
            this.open = true
            this.contentTarget.innerHTML = this.fullContent
            if (this.hasToggleButtonTarget) {
                this.toggleButtonTarget.innerHTML = this.readLessText
            } else {
                event.target.innerHTML = this.readLessText
            }
        } else {
            // Show truncated content
            this.open = false
            this.contentTarget.innerHTML = this.truncatedContent
            if (this.hasToggleButtonTarget) {
                this.toggleButtonTarget.innerHTML = this.readMoreText
            } else {
                event.target.innerHTML = this.readMoreText
            }
        }
    }

    show(event) {
        if (this.type === 'text') return super.show(event)
        this.open = true
        this.element.classList.add('expanded')
        this.contentTarget.style.height = this.totalHeight(this.contentTarget.children) + "px"
        const childrenWithExtra = Array.from(this.contentTarget.children).filter(child => child.classList.contains('extra'))
        childrenWithExtra.forEach((child, index) => {
            child.style.transitionDelay = `${(index + 1) * 50}ms`
            child.classList.remove('hidden')
            setTimeout(() => {
                child.style.opacity = 1
            }, 10)
        }
        )
        this.contentTarget.style.height = this.totalHeight(this.contentTarget.children) + "px"
        if (this.hasTextTarget) {
            this.textTarget.innerHTML = this.readLessText
        } else {
            event.target.innerHTML = this.readLessText
        }
        setTimeout(() => {
            this.contentTarget.style.height = "auto"
            childrenWithExtra.forEach((child) => {
                child.style.transitionDelay = ''
            }
            )
        }, 500)
    }

    hide(event) {
        if (this.type === 'text') return super.hide(event)
        this.open = false
        this.element.classList.remove('expanded')
        this.contentTarget.style.height = this.totalHeight(this.contentTarget.children) + "px"
        const childrenWithoutExtra = Array.from(this.contentTarget.children).filter(child => !child.classList.contains('extra'))
        const childrenWithExtra = Array.from(this.contentTarget.children).filter(child => child.classList.contains('extra'))
        childrenWithExtra.forEach((child) => {
            child.style.opacity = 0
        })
        this.contentTarget.style.height = this.totalHeight(childrenWithoutExtra) + "px"
        if (this.hasTextTarget) {
            this.textTarget.innerHTML = this.readMoreText
        } else {
            event.target.innerHTML = this.readMoreText
        }
        setTimeout(() => {
            childrenWithExtra.forEach(child => child.classList.add('hidden'))
            this.contentTarget.style.height = "auto"
        }, 500)
    }
}
