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
import css from '../styles/zedental.css';
import defaultTheme from 'medium-editor/dist/css/themes/default.min.css';
import 'medium-editor/dist/css/medium-editor.min.css';
import * as editor from './mediumEditor';
import FileUpload from './fileUpload';
import UpdateQuery from './updateQuery';
import ContentEditable from './contentEditable';
import * as swiper from './swiper';

document.addEventListener("turbolinks:load", function(event) {
  var removeLoader = (element) => {
    element.querySelector('#loader').remove()
  }

  const insertLoader = (element) => {
    const loader = '<i id="loader" class="fas fa-circle-notch fa-spin"></i>'
    element.insertAdjacentHTML('afterbegin', loader)
  }

  var uploadImage = (event) => {
    const targetElement = event.target.parentElement.parentElement
    targetElement.firstElementChild.classList.add('invisible')
    insertLoader(targetElement)
    const file = event.target.files[0]
    var callback = (res) => {
      removeLoader(targetElement);
      eval(res.data);
    }
    new FileUpload(file, targetElement.dataset.editableroute, callback).create()
  }

  const insertUploadImgField = (element) => {
    const uploaderTemplate = `<div class='upload-img-icon'>
                                <input type="file" name="editable_field[image]" class="cloudinary-fileupload">
                                <i class="fas fa-cloud-upload-alt"></i>
                              </div>`
    element.insertAdjacentHTML('afterbegin', uploaderTemplate)
    const uploader = element.querySelector('.cloudinary-fileupload')
    uploader.addEventListener('change', (event) => uploadImage(event))
  }

  const hideOrInsertImgUploader = (element) => {
    const icon = element.querySelector('.upload-img-icon')
    if (icon) {
      icon.classList.remove('invisible')
    } else {
      insertUploadImgField(element)
    }
  }

  const hideElementUploader = (element) => {
    const firstChild = element.firstElementChild
    if (firstChild.classList.contains('upload-img-icon')) {
      firstChild.classList.add('invisible')
    }
  }

  // editable image
  const editableImages = document.querySelectorAll('[data-editablekind="image"]');
  for (const element of editableImages) {
    element.addEventListener('mouseover', () => hideOrInsertImgUploader(element))
    element.addEventListener('mouseout', () => hideElementUploader(element))
  }
  // editable content
  const callback = (element) => new UpdateQuery(element).init()
  new ContentEditable('[data-editablekind="text"]', 'blur', callback).init()
});
