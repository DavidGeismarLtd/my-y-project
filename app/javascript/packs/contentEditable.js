import UpdateQuery from './updateQuery.js'
class ContentEditable {
  constructor(selector, eventType, callback){
    this.editables =  document.querySelectorAll(selector);
    this.eventType = eventType;
    this.callback = callback
  }

  init(){
    for (const element of this.editables){
      element.addEventListener(this.eventType, () => this.callback(element))
    }
  }
}

export default ContentEditable
