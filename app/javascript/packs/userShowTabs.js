const invoiceTab = document.getElementById('invoices-heading')
const registrationTab = document.getElementById('registrations-heading')
const registrationContent = document.getElementById('registrations-content')
const invoiceContent = document.getElementById('invoices-content')
invoiceTab.addEventListener('click', () => {
  invoiceTab.classList.add('underline')
  registrationTab.classList.remove('underline')
  invoiceContent.classList.remove('hidden')
  registrationContent.classList.add('hidden')
})

registrationTab.addEventListener('click', () => {
  invoiceTab.classList.remove('underline')
  registrationTab.classList.add('underline')
  registrationContent.classList.remove('hidden')
  invoiceContent.classList.add('hidden')
})
