document.addEventListener("turbolinks:load", () => {
  // const sessionSelect = document.getElementById('session-select');
  // const showSelectedSession = () => {
  //   const target = document.getElementById(sessionSelect.value)
  //   target.classList.remove('hidden')
  // }
  // showSelectedSession()
  console.log('hello')
  const planRadios = document.getElementsByClassName("plan-radio");
  const plans = document.getElementsByClassName("plan");

  const removeBackgroundFromPlans = function() {
    Array.from(plans).forEach(function(plan){
      plan.classList.remove('bg-brand-100')
    })
  }
  Array.from(planRadios).forEach(function(element) {
      element.addEventListener('click',function() {
        removeBackgroundFromPlans()
        this.parentElement.classList.add('bg-brand-100')
      })
    })
});
