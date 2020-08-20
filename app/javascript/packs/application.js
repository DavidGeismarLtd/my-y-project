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
import { DirectUpload } from "@rails/activestorage";

document.addEventListener("turbolinks:load", function(event) {

  var uploadImage = (event) => {
    console.log('fileupload');
    const targetElement = event.target.parentElement.parentElement
    targetElement.firstElementChild.classList.add('invisible')
    const loader = '<i class="fas fa-circle-notch fa-spin"></i>'
    targetElement.insertAdjacentHTML('afterbegin', loader)
    var file = event.target.files[0]
    var dataId = targetElement.dataset.editableid
    const upload = new DirectUpload(file, "/custom_direct_uploads");

    upload.create((error, blob) => {
      if(error){
        console.log(error)
      } else {
        axios.patch(`/editable_fields/${dataId}.js`, {
          editable_field: {
            image: blob.signed_id
          },
        }).then((res) => {
          console.log(res)
          targetElement.querySelector('.fa-circle-notch').remove()
          eval(res.data);
        }).catch((err) => {
          console.log(err);
        })
      }
    })
  }

  // editable image
  var editableImages = document.querySelectorAll('.editable-image');
  for (const element of editableImages) {
    const uploaderTemplate = `<div class='upload-img-icon'><input type="file" name="editable_field[image]" class="cloudinary-fileupload"><i class="fas fa-cloud-upload-alt"></i></div>`
    element.addEventListener('mouseover', () => {
      const iconEdit = element.querySelector('.upload-img-icon')
      if (iconEdit) {
        iconEdit.classList.remove('invisible')
      } else {
        element.insertAdjacentHTML('afterbegin', uploaderTemplate)
        var uploader = element.querySelector('.cloudinary-fileupload')
        uploader.addEventListener('change', (event) => uploadImage(event))
      }
    })
    element.addEventListener('mouseout', () => {
      console.log('mouseout')
      const firstChild = element.firstElementChild
      if (firstChild.classList.contains('upload-img-icon')) {
        firstChild.classList.add('invisible')
      }
    })
  }
  // editable content
  var editableContents = document.querySelectorAll('.editable');
  for (const element of editableContents) {
    const uploaderTemplate = `<div class='upload-img-icon'><input type="file" name="editable_field[image]" class="cloudinary-fileupload"><i class="fas fa-cloud-upload-alt"></i></div>`
    element.addEventListener('mouseover', () => {
      const iconEdit = element.querySelector('.editor-icon')
      if (iconEdit) {
        iconEdit.classList.remove('invisible')
      } else {
        element.insertAdjacentHTML('afterbegin', '<i class="far fa-edit editor-icon"></i>')
      }
    })
    element.addEventListener('mouseout', () => {
      console.log('mouseout')
      const firstChild = element.firstElementChild
      if (firstChild.classList.contains('editor-icon')) {
        firstChild.classList.add('invisible')
      }
    })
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

  editor.subscribe('editableInput', (event) => {
    var element = event.target;
    element.style.borderColor = 'orange';
    var icon = element.firstElementChild
    icon.style.color = 'orange';
  });
  console.log(editor)
});
