document.addEventListener("turbolinks:load", () => {
  const headerSearchInput = document.getElementById('header-search-programs')
  console.log('heyyyy')
  document.getElementById('header-search-icon').addEventListener('click', () => {
    console.log('clicked')
    headerSearchInput.classList.toggle('w-0')
    headerSearchInput.classList.toggle('w-100')
  })
})
