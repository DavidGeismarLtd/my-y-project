document.addEventListener("turbolinks:load", function() {
  const mobileMenu = document.getElementById("mobile-menu");
  const toggleMobileMenu = document.getElementById("toggle-mobile-menu");
  if (mobileMenu) {
    toggleMobileMenu.addEventListener("click", () => {
      if (mobileMenu.classList.contains('h-0')) {
        mobileMenu.classList.remove('overflow-hidden')
        mobileMenu.classList.remove('h-0');
        mobileMenu.classList.add('h-full');
      } else {
        mobileMenu.classList.add('overflow-hidden')
        mobileMenu.classList.add('h-0');
        mobileMenu.classList.remove('h-full');
      }
    })
  }

  const skillsMobileMenu = document.getElementById("skills-mobile-menu");
  const skillstoggleMobileMenu = document.getElementById("skills-mobile-menu-toggle");
  if (skillsMobileMenu) {
    skillstoggleMobileMenu.addEventListener("click", () => {
      skillstoggleMobileMenu.classList.toggle("active");
      if(skillstoggleMobileMenu.classList.contains("active")) {
        skillsMobileMenu.style.maxHeight = skillsMobileMenu.scrollHeight + "px";
      }
      else {
        skillsMobileMenu.style.maxHeight = 0;
      }
    })
  }
});
