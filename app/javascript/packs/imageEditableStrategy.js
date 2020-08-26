import FileUpload from './fileUpload';
import Loader from './loader.js'

class ImageEditableStrategy {
  constructor(target){
    this.target = target;
    this.loader = new Loader(target);
  }
  apply(){
    this.target.addEventListener('mouseover', () => this.hideOrInsertImgUploader())
    this.target.addEventListener('mouseout', () => this.hideElementUploader())
  }

  insertUploadImgField(){
    const uploaderTemplate = `<div class='upload-img-icon'>
                                <input type="file" name="editable_field[image]" class="cloudinary-fileupload">
                                <i class="fas fa-cloud-upload-alt"></i>
                              </div>`
    this.target.insertAdjacentHTML('afterbegin', uploaderTemplate)
    const uploader = this.target.querySelector('.cloudinary-fileupload')
    uploader.addEventListener('change', (event) => this.uploadImage(event))
  }

  hideOrInsertImgUploader(){
    const icon = this.target.querySelector('.upload-img-icon')
    if (icon) {
      icon.classList.remove('invisible')
    } else {
      this.insertUploadImgField()
    }
  }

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

  hideElementUploader(){
    const firstChild = this.target.firstElementChild
    if (firstChild.classList.contains('upload-img-icon')) {
      firstChild.classList.add('invisible')
    }
  }
}

export default ImageEditableStrategy
