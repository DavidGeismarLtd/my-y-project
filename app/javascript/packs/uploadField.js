import Loader from './loader.js';
import FileUpload from './fileUpload';
class UploadField {
  constructor(element){
    this.parent = element;
    this.loader = new Loader(element);
    this.template = `<div class='upload-img-icon'>
                        <input type="file" name="editable_field[image]" class="cloudinary-fileupload">
                        <i class="fas fa-cloud-upload-alt"></i>
                      </div>`;
  }

  init(){
    this.insert();
    this.setup();
  }

  isPresent() {
    this.ref() ? true : false
  }

  show(){
    this.ref().classList.remove('invisible')
  }

  hide(){
    this.ref() ? this.ref().classList.add('invisible') : null
  }

  ref(){
    return this.parent.querySelector('.upload-img-icon')
  }

  insert(){
    this.parent.insertAdjacentHTML('afterbegin', this.template)
  }

  setup(){
    const uploader = this.parent.querySelector('.cloudinary-fileupload');
    uploader.addEventListener('change', (event) => this.uploadImage(event));
  }

  remove(){
    this.parent.querySelector('#loader').remove()
  }
  // TODO extract this into its own class too
  uploadImage(event){
    const targetElement = event.target.parentElement.parentElement
    targetElement.firstElementChild.classList.add('invisible')
    this.loader.insert()
    const file = event.target.files[0]
    var callback = (res) => {
      this.loader.remove()
      eval(res.data);
    }
    new FileUpload(file, targetElement.dataset.editableroute, callback).create()
  }
}

export default UploadField
