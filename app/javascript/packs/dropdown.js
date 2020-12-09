const initDropdown = () => {
  const dropdownTriggers = document.getElementsByClassName('dropdown')
  const watchDropdown = (trigger) => {
    const target = document.getElementById(trigger.dataset.targetId)
    trigger.addEventListener('mouseenter', () => {
      target.classList.remove('hidden')
    });
    trigger.addEventListener('mouseleave', () => {

      target.classList.add('hidden')
    });
  }
  Array.from(dropdownTriggers).forEach((trigger) => {
    console.log(trigger)
    watchDropdown(trigger)
  })
}

export { initDropdown };
