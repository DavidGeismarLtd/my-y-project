
import 'swiper/swiper-bundle.css';
// import Swiper JS
import Swiper, { Pagination, Autoplay } from 'swiper';
Swiper.use([Autoplay])
Swiper.use([Pagination]);
document.addEventListener("turbolinks:load", function(event) {
  const swiperDesktop = new Swiper('.swiper-container-desktop', {
    autoplay: {
      delay: 5000,
    },
    // Navigation arrows
    navigation: {
      nextEl: '.swiper-button-next',
      prevEl: '.swiper-button-prev',
    },
    pagination: {
      el: '.swiper-pagination',
      clickable: true,
      renderBullet: function (index, className) {
        return `<div class="${className} bg-gray-400 text-gray-200 p-2 rounded-full w-8 h-8 m-4"></div>`;
      },
    },
    effect: "cube",
    speed: 600,
    fadeEffect: {
      crossFade: true
    },
  });

  const swiperMobile = new Swiper('.swiper-container-mobile', {
    // autoplay: {
    //   delay: 5000,
    // },
    slidesPerView: 1,
    spaceBetween: 20,
    // Navigation arrows
    navigation: {
      nextEl: '.swiper-button-next',
      prevEl: '.swiper-button-prev',
    },
    breakpoints: {
      640: {
        slidesPerView: 1,
      },
    }
  });
});
