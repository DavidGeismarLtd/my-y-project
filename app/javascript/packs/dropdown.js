const initDropdown = () => {
  const dropdown = document.getElementById('dropdown');
  const dropdown_trigger = document.getElementById('trainings');
  dropdown_trigger.addEventListener('mouseenter', () => { 
    dropdown.classList.remove('hidden')
  });
  dropdown_trigger.addEventListener('mouseleave', () => { 
    dropdown.classList.add('hidden')
  });
}

export { initDropdown };
