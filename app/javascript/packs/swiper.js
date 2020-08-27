
import 'swiper/swiper-bundle.css';
// import Swiper JS
import Swiper, { Pagination } from 'swiper';
Swiper.use([Pagination]);
document.addEventListener("turbolinks:load", function(event) {
  const swiperDesktop = new Swiper('.swiper-container-desktop', {
    pagination: {
      el: '.swiper-pagination',
      clickable: true,
      renderBullet: function (index, className) {
        return `<div class="${className} bg-gray-400 text-white p-2 rounded-full w-8 h-8 m-4"></div>`;
      },
    },
  });

  const swiperMobile = new Swiper('.swiper-container-mobile', {
    slidesPerView: 1,
    spaceBetween: 20,
    pagination: {
      el: '.swiper-pagination',
      clickable: true,
    },
    breakpoints: {
      640: {
        slidesPerView: 2,
      },
    }
  });
});
