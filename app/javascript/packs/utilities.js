const classToggle = (el, ...args) => args.map(e => el.classList.toggle(e))
// Returns a function, that, as long as it continues to be invoked, will not
// be triggered. The function will be called after it stops being called for
// `wait` milliseconds
const debounce = (func, wait) => {
  let timeout;
  return function executedFunction(...args) {
    const later = () => {
      clearTimeout(timeout);
      func(...args);
    };
    clearTimeout(timeout);
    timeout = setTimeout(later, wait);
  };
};


const loaderTemplate = () => "<div class='bg-black opacity-75 animated fadeIn fixed inset-0 overflow-y-auto flex items-center justify-center md:inset-0 h-modal sm:h-full' style='background-color: rgba(0, 0, 0, 0.8); z-index: 9999;'><i class='fas fa-circle-notch fa-spin'></i></div>"

export { classToggle, debounce, loaderTemplate };
