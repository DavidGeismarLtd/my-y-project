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
import MediumEditor from 'medium-editor';
import axios from 'axios'
import { saveField, getAssociatedSaveButton } from './saveField';

document.addEventListener("turbolinks:load", function(event) {
  var CLOUDINARY_URL = 'https://api.cloudinary.com/v1_1/dockcyr0z/auto/upload'
  var CLOUDINARY_UPLOAD_PRESET = 'fw5hnxu7'
  var fileUploads = document.querySelectorAll('.cloudinary-fileupload')
  for (const fileUpload of fileUploads) {
    fileUpload.addEventListener('change', (event) => {
    var file = event.target.files[0]
    var formData = new FormData();
    formData.append('file', file);
    formData.append('upload_preset', CLOUDINARY_UPLOAD_PRESET);
    axios({
      url: CLOUDINARY_URL,
      method: 'POST',
      headers: {
        'Content-Type': 'application/x-www-form-urlencoded'
      },
      data: formData
    }).then((res) =>{
      // update url server side
      // on success update image client side
    }).catch((err) => {
      console.log(err)
    })
  })
  }
  var saveButtons = document.querySelectorAll('.save-buttons');
  for (const button of saveButtons) {
    button.addEventListener('click', (event) => {
      saveField(event.target)
    })
  };
  var elements = document.querySelectorAll('.editable');
  for (const element of elements) {
	  element.addEventListener('focusin', (event) => {
      const element = event.target
      const dataId = element.dataset.editableid
      console.log(dataId);
      var saveButton = document.getElementById(`save-field-${dataId}`)
      const bottom = window.scrollY + element.getBoundingClientRect().bottom;
      const right = window.scrollX + element.getBoundingClientRect().right;
      saveButton.style.top = `${bottom}px`;
      saveButton.style.left = `${right}px`;
      saveButton.classList.remove('hidden')
    })
    // element.addEventListener('focusout', (event) => {
    //   const element = event.target
    //   const dataId = element.dataset.editableid
    //   var saveButton = document.getElementById(`save-field-${dataId}`)
    //   saveButton.classList.add('hidden')
    // })
	}
  // get all elements that are editable if we have an admin cookie
  // add at the top right side a save button
  var editor = new MediumEditor('.editable', {
      toolbar: {
          /* These are the default options for the toolbar,
             if nothing is passed this is what is used */
          allowMultiParagraphSelection: true,
          buttons: ['bold', 'italic', 'underline', 'anchor', 'h2', 'h3', 'quote'],
          diffLeft: 0,
          diffTop: -10,
          firstButtonClass: 'medium-editor-button-first',
          lastButtonClass: 'medium-editor-button-last',
          relativeContainer: null,
          standardizeSelectionStart: false,
          static: false,
          /* options which only apply when static is true */
          align: 'center',
          sticky: false,
          updateOnEmptySelection: false
      }
  });

  editor.subscribe('editableInput', function (event, editable) {
    var element = event.target;
    var saveButton = getAssociatedSaveButton(element);
    saveButton.style.backgroundColor = 'orange';
  });
  console.log(editor)
});
