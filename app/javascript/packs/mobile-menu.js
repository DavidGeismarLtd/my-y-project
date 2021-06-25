document.addEventListener("turbolinks:load", function() {

  const mobileMenu = document.getElementById("mobile-menu");
  const closeMobileMenu = document.getElementById("close-mobile-menu");
  const openMobileMenu = document.getElementById("open-mobile-menu");
  const body = document.body;
  
  if (mobileMenu) {
    closeMobileMenu.addEventListener("click", () => {
      body.style.position = '';
      body.style.top = '';
      body.style.height = '';
      body.style.overflowY = '';
      mobileMenu.classList.add('hidden');
    })
    openMobileMenu.addEventListener("click", () => {
      body.style.height = '100vh';
      body.style.overflowY = 'hidden';
      mobileMenu.classList.remove('hidden');
    })
  }
});
