const initCategoriesDropdown = () => {
  let categories = document.getElementById("categories")
  let categoriesToggle = document.getElementById("categories-toggle")

  categories.addEventListener('click', () => {
    categoriesToggle.classList.toggle('hidden')
  })
}

export { initCategoriesDropdown };
