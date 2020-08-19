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
import * as ActiveStorage from "@rails/activestorage"


document.addEventListener("turbolinks:load", function(event) {
  //   ActiveStorage.start()
  //   document.addEventListener("direct-upload:initialize", event => {
  //     console.log('initialize')
  //     const { target, detail } = event
  //     const { id, file } = detail
  //     target.insertAdjacentHTML("beforebegin", `
  //       <div id="direct-upload-${id}" class="direct-upload direct-upload--pending">
  //         <div id="direct-upload-progress-${id}" class="direct-upload__progress" style="width: 0%"></div>
  //         <span class="direct-upload__filename"></span>
  //       </div>
  //     `)
  //     target.previousElementSibling.querySelector(`.direct-upload__filename`).textContent = file.name
  //   })
  //
  // document.addEventListener("direct-upload:start", event => {
  //   console.log('start')
  //   const { id } = event.detail
  //   const element = document.getElementById(`direct-upload-${id}`)
  //   element.classList.remove("direct-upload--pending")
  // })
  //
  // document.addEventListener("direct-upload:progress", event => {
  //   console.log('progress')
  //   const { id, progress } = event.detail
  //   const progressElement = document.getElementById(`direct-upload-progress-${id}`)
  //   progressElement.style.width = `${progress}%`
  // })
  //
  // document.addEventListener("direct-upload:error", event => {
  //   event.preventDefault()
  //   const { id, error } = event.detail
  //   const element = document.getElementById(`direct-upload-${id}`)
  //   element.classList.add("direct-upload--error")
  //   element.setAttribute("title", error)
  // })
  //
  // document.addEventListener("direct-upload:end", event => {
  //   const { id } = event.detail
  //   const element = document.getElementById(`direct-upload-${id}`)
  //   element.classList.add("direct-upload--complete")
  // })
  //
  // var saveButtons = document.querySelectorAll('.save-buttons');
  // for (const button of saveButtons) {
  //   button.addEventListener('click', (event) => {
  //     saveField(event.target)
  //   })
  // };

  var elements = document.querySelectorAll('.editable');
  for (const element of elements) {
	  // element.addEventListener('focusin', (event) => {
    //   const element = event.target
    //   const dataId = element.dataset.editableid
    //   console.log(dataId);
    //   var saveButton = document.getElementById(`save-field-${dataId}`)
    //   if (saveButton.classList.contains('image-editor')){
    //     console.log('img editor')
    //     const top = window.scrollY + element.getBoundingClientRect().top;
    //     const right = window.scrollX + element.getBoundingClientRect().right;
    //     saveButton.style.top = `${top}px`;
    //     saveButton.style.left = `${right}px`;
    //   } else {
    //     console.log('text editor')
    //     const bottom = window.scrollY + element.getBoundingClientRect().bottom;
    //     const right = window.scrollX + element.getBoundingClientRect().right;
    //     saveButton.style.top = `${bottom}px`;
    //     saveButton.style.left = `${right}px`;
    //   }
    //   saveButton.classList.remove('hidden')
    // })

    element.addEventListener('mouseover', () => {
      const iconEdit = element.querySelector('.editor-icon, .upload-img-icon')
      if (iconEdit) {
        iconEdit.classList.remove('invisible')
      } else {
        if (element.classList.contains('editable-image')){
          element.insertAdjacentHTML('afterbegin', '<i class="fas fa-cloud-upload-alt upload-img-icon"></i>')
        } else {
          element.insertAdjacentHTML('afterbegin', '<i class="far fa-edit editor-icon"></i>')
        }
      }
    })

    element.addEventListener('mouseout', () => {
      console.log('mouseout')
      const firstChild = element.firstElementChild
      if (firstChild.classList.contains('editor-icon')) {
        firstChild.classList.add('invisible')
      } else if (firstChild.classList.contains('upload-img-icon')) {
        firstChild.classList.add('invisible')
      }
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
