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

const loaderTemplate = () => '<div class="fa-3x text-center h-screen"> <i id="loader" class="fas fa-circle-notch fa-spin"></i></div>'
export { classToggle, debounce, loaderTemplate };
