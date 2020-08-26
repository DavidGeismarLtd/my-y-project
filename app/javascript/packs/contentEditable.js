import TextEditableStrategy from './textEditableStrategy.js'
import ImageEditableStrategy from './imageEditableStrategy.js'
class ContentEditable {
  constructor(editableKind){
    this.editables =  document.querySelectorAll(`[data-editablekind='${editableKind}']`);
    this.editionStrategy = this.getStrategy(editableKind)
  }

  init(){
    for (const element of this.editables){
      new this.editionStrategy(element).apply();
    }
  }

  getStrategy(editableKind){
    switch(editableKind) {
      case 'text':
        return TextEditableStrategy
        break;
      case 'image':
        return ImageEditableStrategy
        break
      default:
        return TextEditableStrategy
    }
  }
}

export default ContentEditable
