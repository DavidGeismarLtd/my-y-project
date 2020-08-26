
import 'swiper/swiper-bundle.css';
// import Swiper JS
import Swiper from 'swiper';
document.addEventListener("turbolinks:load", function(event) {
  var swiper = new Swiper('.swiper-container-desktop');
  var swiper = new Swiper('.swiper-container-mobile');
});
