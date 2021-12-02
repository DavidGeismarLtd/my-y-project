const initDropdown = () => {
  const toggleDropdown = (event) => {
    const dropDownMenus = document.getElementsByClassName('dropdown-menu');
    const dropDownTarget = event.target.closest('.dropdown');

    for (let menu of dropDownMenus) {
      menu.classList.add('hidden');
    }

    if (dropDownTarget) {
      const dropDownMenu = document.getElementById(dropDownTarget.dataset.targetId)
      dropDownMenu.classList.toggle('hidden')
    }
  }

  document.addEventListener('click', toggleDropdown);
}

export { initDropdown };
