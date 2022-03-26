document.addEventListener("DOMContentLoaded", () => {
  const planRadios = document.getElementsByClassName("plan-radio");
  const plans = document.getElementsByClassName("plan");

  const removeBackgroundFromPlans = function() {
    Array.from(plans).forEach(function(plan){
      plan.classList.remove('bg-brand-500', 'text-white')
    })
  }
  Array.from(planRadios).forEach(function(element) {
    element.addEventListener('click',function() {
      removeBackgroundFromPlans()
      if (this.checked) {
        this.parentElement.classList.add('bg-brand-500', 'text-white')
      }
    })
  })

  const optionCheckboxes = document.getElementsByClassName("option-checkbox");
  const options = document.getElementsByClassName("option");

  const removeBackgroundFromOptions = function() {
    Array.from(options).forEach(function(option){
      option.classList.remove('bg-brand-500', 'text-white')
    })
  }
  Array.from(optionCheckboxes).forEach(function(element) {
    element.addEventListener('click',function() {
      removeBackgroundFromOptions()
      if (this.checked) {
        this.parentElement.classList.add('bg-brand-500', 'text-white')
      }
    })
  })
});
