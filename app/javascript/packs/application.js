// This file is automatically compiled by Webpack, along with any other files
// present in this directory. You're encouraged to place your actual application logic in
// a relevant structure within app/javascript and only use these pack files to reference
// that code so it'll be compiled.

require("@rails/ujs").start()
require("@rails/activestorage").start()
require("channels")


// Uncomment to copy all static images under ../images to the output folder and reference
// them with the image_pack_tag helper in views (e.g <%= image_pack_tag 'rails.png' %>)
// or the `imagePath` JavaScript helper below.
//
// const images = require.context('../images', true)
// const imagePath = (name) => images(name, true)
import css from '../styles/yunoo.css';
import 'controllers';
import defaultTheme from 'medium-editor/dist/css/themes/default.min.css';
import 'medium-editor/dist/css/medium-editor.min.css';
import 'flag-icon-css/css/flag-icons.min.css'
import * as editor from './mediumEditor';
import ContentEditable from './contentEditable';
import LazyLoad from "vanilla-lazyload";
import './session_selectable';
import Accordion from 'accordion-js';
import 'accordion-js/dist/accordion.min.css';
import 'controllers'
require('./linkTargetBlankInRichText');
require('./filterProducts');
require('./dropdown');
require('./mobileMenu');
require('./langSwitch');
require('./mobileMenu');
require('./flash');
require('./buyMeOnScrollProgram');
require('./datalayer');
require('./modal');
require('./cookieBanner')
require('./remoteModal')
require('./enrollCollaboratorModal');
require('./enrollCollaboratorToLearningItemsModal');
require('./organizationDashboard');
require('./remoteModal');
require('./popup_collaborators');

// const fireEvent = (eventName, details) => {
//   const myEvent = new CustomEvent(eventName, details);
//   event.target.dispatchEvent(myEvent);
// }

document.addEventListener("DOMContentLoaded", function (event) {

  history.scrollRestoration = 'manual'
  // // lazyloading images
  var lazyLoadInstance = new LazyLoad({});
  // const filters = document.getElementsByClassName('filter')
  //
  // Array.from(filters).forEach(filter => {
  //   filter.addEventListener('click', () => {
  //     console.log('clickerd')
  //     console.log(lazyLoadInstance);
  //     lazyLoadInstance.update(document.querySelectorAll(".lazy"));
  //   })
  // })
  // editable images
  new ContentEditable('image').init();
  // editable content
  new ContentEditable('text').init();
});

// require("trix")
// require("@rails/actiontext")
