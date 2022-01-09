
import 'swiper/swiper-bundle.css';
// import Swiper JS
import Swiper, { Pagination, Navigation } from 'swiper';
// import Swiper and modules styles
Swiper.use([Navigation])
Swiper.use([Pagination]);
document.addEventListener("turbolinks:load", function(event) {
  const swiper = new Swiper('.swiper', {
    // If we need pagination
    // pagination: {
    //   el: '.swiper-pagination',
    // },
    slidesPerView: 1,

    // Navigation arrows
    navigation: {
      nextEl: '.swiper-button-next',
      prevEl: '.swiper-button-prev',
    },

    // And if we need scrollbar
    scrollbar: {
      el: '.swiper-scrollbar',
    },
  });
});
