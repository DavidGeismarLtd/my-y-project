import { classToggle } from './utilities'

document.addEventListener("turbolinks:load", () => {
  const headerSearchInputMobile = document.getElementById('header-search-programs-mobile')
  const headerSearchInputDesktop = document.getElementById('header-search-programs')
  const logo = document.getElementById('logo-header')
  const burgermenu = document.getElementById('open-mobile-menu')
  const programHero = document.getElementById('hero-programs')
  const programList = document.getElementById('program-list')
  const closeSearch = document.getElementById('close-search')
  const searchIconMobile = document.getElementById('header-search-icon-mobile')
  const hearderMobile = document.getElementById('header-mobile-search')
  const heroTitle = document.getElementById('hero-title')
  const heroSubTitle = document.getElementById('hero-subtitle')

  headerSearchInputDesktop.addEventListener('focus', () => {
    classToggle(programHero, 'opacity-0', '-mb-64')
    classToggle(heroTitle, 'hidden')
  })

  headerSearchInputDesktop.addEventListener('blur', () => {
    classToggle(programHero, 'opacity-0', '-mb-64')
    classToggle(heroTitle, 'hidden')
  })

  const updateHeader = () => {
    classToggle(hearderMobile, '-mt-16')
    classToggle(searchIconMobile, 'hidden', 'z-10')
    classToggle(closeSearch, 'hidden', 'z-10')
  }

  searchIconMobile.addEventListener('click', () => {
    classToggle(programHero, 'opacity-0', '-mb-64')
    classToggle(heroTitle, 'hidden')
    classToggle(heroSubTitle, 'hidden')
    updateHeader()
    headerSearchInputMobile.focus();
  })

  closeSearch.addEventListener('click', () => {
    classToggle(heroTitle, 'hidden')
    classToggle(heroSubTitle, 'hidden')
    classToggle(programHero, 'opacity-0', '-mb-64')
    updateHeader()
  })
})
