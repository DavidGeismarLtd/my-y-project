document.addEventListener("DOMContentLoaded", () => {
  const sessionSelectables = document.getElementsByClassName('session-selectable')
  const sessionContainers = document.getElementsByClassName('session-container')
  const hiddenFieldSession = document.getElementById('checkout_learning_item_global_id')
  const resetSessions = () => {
    Array.from(sessionContainers).forEach(function(sessionContainer){
      if (!sessionContainer.classList.contains('medium-bg-primary')){
        sessionContainer.classList.add('medium-bg-primary')
      }
      if (sessionContainer.classList.contains('bg-primary')){
        sessionContainer.classList.remove('bg-primary', 'text-color-primary')
      }
    })
  }
  if (sessionSelectables) {
    Array.from(sessionSelectables).forEach(function(element) {
      element.addEventListener("change", () => {
        hiddenFieldSession.value = element.dataset.learningItemGlobalId
        resetSessions()
        element.closest('.session-container').classList.remove("medium-bg-primary");
        element.closest('.session-container').classList.add("bg-primary", 'text-color-primary');
      })
    });
  }
});
