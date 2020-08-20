import axios from 'axios'

export const saveField = (button) => {
  var dataId = button.dataset.associatedid
  var field = document.querySelector(`[data-editableid="${dataId}"]`);
  console.log(field.innerHTML)
  axios.patch(`/editable_fields/${dataId}`, {
    value: field.innerHTML,
  })
  .then(function (response) {
    button.style.backgroundColor = 'green';
  })
  .catch(function (error) {
    console.log(error);
    button.style.backgroundColor = 'red';
  });
  // get html value of element with data-attribute
}

export const getAssociatedEditIconButton = (element) => {
    const icon = element.firstElementChild
    return document.getElementById(`save-field-${dataId}`)
}


export default saveField
