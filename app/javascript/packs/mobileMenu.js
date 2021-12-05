document.addEventListener("turbolinks:load", function() {
  const mobileMenu = document.getElementById("mobile-menu");
  const toggleMobileMenu = document.getElementById("toggle-mobile-menu");
  if (mobileMenu) {
    toggleMobileMenu.addEventListener("click", () => {
      if (mobileMenu.classList.contains('max-h-0')) {
        mobileMenu.classList.remove('overflow-hidden')
        mobileMenu.classList.remove('max-h-0');
        mobileMenu.style.maxHeight = mobileMenu.scrollHeight + "px";
      } else {
        mobileMenu.classList.add('overflow-hidden')
        skillsMobileMenu.style.maxHeight = 0;
        mobileMenu.classList.add('max-h-0');
      }
    })
  }
  const skillsMobileMenu = document.getElementById("skills-mobile-menu");
  const skillstoggleMobileMenu = document.getElementById("skills-mobile-menu-toggle");
  if (skillsMobileMenu) {
    skillstoggleMobileMenu.addEventListener("click", () => {
      skillstoggleMobileMenu.classList.toggle("active");
      if(skillstoggleMobileMenu.classList.contains("active")) {
        mobileMenu.style.maxHeight = mobileMenu.scrollHeight + skillsMobileMenu.scrollHeight + "px" ;
        skillsMobileMenu.style.maxHeight = skillsMobileMenu.scrollHeight + "px" ;

      }
      else {
        skillsMobileMenu.style.maxHeight = 0;
      }
    })
  }
});
