
import 'swiper/swiper-bundle.css';
// import Swiper JS
import Swiper, { Pagination, Navigation } from 'swiper';
// import Swiper and modules styles
Swiper.use([Navigation])
Swiper.use([Pagination]);
document.addEventListener("DOMContentLoaded", function(event) {
  const swiper = new Swiper('.swiper', {
    slidesPerView: 1,
    watchOverflow: true,
    breakpoints: {
      768: {
        slidesPerView: 2,
        spaceBetween: 30
      },
    },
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
