import UploadField from './uploadField.js'

class ImageEditableStrategy {
  constructor(target){
    this.target = target;
    this.uploadField = new UploadField(target);
  }
  apply(){
    this.target.addEventListener('mouseover', () => this.hideOrInsertImgUploader())
    this.target.addEventListener('mouseout', () => this.hideElementUploader())
  }

  hideOrInsertImgUploader(){
    const icon = this.target.querySelector('.upload-img-icon')
    if (icon) {
      icon.classList.remove('invisible')
    } else {
      this.uploadField.init()
    }
  }

  hideElementUploader(){
    const firstChild = this.target.firstElementChild
    if (firstChild.classList.contains('upload-img-icon')) {
      firstChild.classList.add('invisible')
    }
  }
}

export default ImageEditableStrategy
