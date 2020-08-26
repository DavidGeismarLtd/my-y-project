
import 'swiper/swiper-bundle.css';
// import Swiper JS
import Swiper from 'swiper';
document.addEventListener("turbolinks:load", function(event) {
  const swiperDesktop = new Swiper('.swiper-container-desktop');
  const swiperMobile = new Swiper('.swiper-container-mobile');
});
