import UpdateQuery from './updateQuery.js'
class ContentEditable {
  constructor(selector, eventType){
    this.editables =  document.querySelectorAll(selector);
    this.eventType = eventType;
  }

  init(){
    console.log('init')
    for (const element of this.editables){
      element.addEventListener(this.eventType, () => new UpdateQuery(element).init() )
    }
  }
}

export default ContentEditable
