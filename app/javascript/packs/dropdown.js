const initDropdown = () => {
  
  const programDropdown = document.getElementById('programs-items');
  const programDropdownTrigger = document.getElementById('programs-dropdown');
  programDropdownTrigger.addEventListener('mouseenter', () => {
    programDropdown.classList.remove('hidden')
  });
  programDropdownTrigger.addEventListener('mouseleave', () => {
    programDropdown.classList.add('hidden')
  });

  const accountDropdown = document.getElementById('account-items');
  const accountDropdownTrigger = document.getElementById('account-dropdown');
  accountDropdownTrigger.addEventListener('mouseenter', () => {
    accountDropdown.classList.remove('hidden')
  });
  accountDropdownTrigger.addEventListener('mouseleave', () => {
    accountDropdown.classList.add('hidden')
  });
}

export { initDropdown };
