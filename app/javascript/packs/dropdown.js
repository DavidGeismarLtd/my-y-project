const initDropdown = () => {
  const toggleDropdown = (event) => {
    const dropDownMenus = document.getElementsByClassName('dropdown-menu');
    const dropDownTarget = event.target.closest('.dropdown');

    if (dropDownTarget) {
      const dropDownMenu = document.getElementById(dropDownTarget.dataset.targetId)
      dropDownMenu.classList.toggle('hidden')
    } else {
      for (let menu of dropDownMenus) {
        menu.classList.add('hidden');
      }
    }
  }

  document.addEventListener('click', toggleDropdown);
}

export { initDropdown };
