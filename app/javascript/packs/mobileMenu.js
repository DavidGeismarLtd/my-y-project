document.addEventListener("turbolinks:load", function() {
  const mobileMenu = document.getElementById("mobile-menu");
  const mobileSubMenus = document.getElementsByClassName('mobile-submenu')
  const mobileSubMenusHeader = document.getElementsByClassName('mobile-submenu-header')
  const toggleMobileMenu = document.getElementById("toggle-mobile-menu");
  if (mobileMenu) {
    toggleMobileMenu.addEventListener("click", () => {
      if (mobileMenu.classList.contains('max-h-0')) {
        mobileMenu.classList.remove('overflow-hidden')
        mobileMenu.classList.remove('max-h-0');
        mobileMenu.style.maxHeight = mobileMenu.scrollHeight + "px";
      } else {
        mobileMenu.classList.add('overflow-hidden')
        // all menu within set height to 0
        Array.from(mobileSubMenusHeader).forEach((submenuHeader) => {
          submenuHeader.classList.remove('active')
        })
        Array.from(mobileSubMenus).forEach((submenu) => {
          submenu.style.maxHeight = 0;
        })
        mobileMenu.classList.add('max-h-0');
      }
    })
  }

  const activeSubmenusTargets = (activeSubmenuHeaders) => {
    let activeSubmenusTargets = []
    Array.from(activeSubmenuHeaders).forEach((activeSubmenuHeader) => {
      activeSubmenusTargets.push(document.getElementById(activeSubmenuHeader.dataset['submenuTarget']))
    })
    return activeSubmenusTargets
  }

  const activeSubmenusTotalHeight = () => {
    let activeSubmenuHeaders = document.getElementsByClassName('mobile-submenu-header active');
    let activeTargets = activeSubmenusTargets(activeSubmenuHeaders);
    let totalActiveSubmenuHeight = 0;
    activeTargets.forEach((activeSubmenuHeader) => {
      totalActiveSubmenuHeight += activeSubmenuHeader.scrollHeight
    })
    return totalActiveSubmenuHeight;
  }

  Array.from(mobileSubMenusHeader).forEach((subMenuHeader) => {
    subMenuHeader.addEventListener("click", () => {
      subMenuHeader.classList.toggle("active");
      let subMenuTarget = document.getElementById(subMenuHeader.dataset['submenuTarget'])
      if(subMenuHeader.classList.contains("active")) {
        mobileMenu.style.maxHeight = mobileMenu.scrollHeight + activeSubmenusTotalHeight() + "px" ;
        subMenuTarget.style.maxHeight = subMenuTarget.scrollHeight + "px" ;
      }
      else {
        subMenuTarget.style.maxHeight = 0;
      }
    })
  });
});
