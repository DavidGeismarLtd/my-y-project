// This file is automatically compiled by Webpack, along with any other files
// present in this directory. You're encouraged to place your actual application logic in
// a relevant structure within app/javascript and only use these pack files to reference
// that code so it'll be compiled.

require("@rails/ujs").start()
require("turbolinks").start()
require("@rails/activestorage").start()
require("channels")


// Uncomment to copy all static images under ../images to the output folder and reference
// them with the image_pack_tag helper in views (e.g <%= image_pack_tag 'rails.png' %>)
// or the `imagePath` JavaScript helper below.
//
// const images = require.context('../images', true)
// const imagePath = (name) => images(name, true)
import css from '../styles/yunoo.css';
import defaultTheme from 'medium-editor/dist/css/themes/default.min.css';
import 'medium-editor/dist/css/medium-editor.min.css';
import 'flag-icon-css/css/flag-icons.min.css'
import * as editor from './mediumEditor';
import ContentEditable from './contentEditable';
import './session_selectable';
require('./linkTargetBlankInRichText');
require('./filterPrograms');
require('./dropdown');
require('./mobileMenu');
require('./langSwitch');
require('./mobileMenu');
require('./flash');
require('./swiper');
require('./buyMeOnScrollProgram');
require('./datalayer');
require('./modal');
require('./cookieBanner')
require('./referrer')

// global.sendToGTM = function sendToGTM(params){
//   console.log(process.env.RAILS_ENV)
//   if (process.env.RAILS_ENV == "production") {
//     console.log(params)
//     console.log(datalayer)
//     window.dataLayer = window.dataLayer || [];
//     dataLayer.push({ ecommerce: null });
//     datalayer.push(JSON.parse(params))
//     console.log(datalayer)
//   }
// }

document.addEventListener("turbolinks:load", function (event) {
  history.scrollRestoration = 'manual'
  // editable images
  new ContentEditable('image').init();
  // editable content
  new ContentEditable('text').init();
});
