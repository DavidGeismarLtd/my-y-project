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

import { saveField, getAssociatedSaveButton } from './saveField';

document.addEventListener("turbolinks:load", function(event) {
  var saveButtons = document.querySelectorAll('.save-buttons');
  for (const button of saveButtons) {
    button.addEventListener('click', (event) => {
      saveField(event.target)
    })
  }
  var elements = document.querySelectorAll('.editable');
  for (const element of elements) {
	  element.addEventListener('focusin', (event) => {
      const element = event.target
      const dataId = element.dataset.editableid
      console.log(dataId);
      var saveButton = document.getElementById(`save-field-${dataId}`)
      const bottom = window.scrollY + element.getBoundingClientRect().bottom
      const left = window.scrollX + element.getBoundingClientRect().left
      console.log(bottom)
      console.log(left)
      saveButton.style.bottom = `${bottom}px`;
      saveButton.style.left = `${left}px`;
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
