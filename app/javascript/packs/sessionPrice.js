document.addEventListener("turbolinks:load", () => {
  const sessionSelect = document.getElementById('session-select');
  const showSelectedSession = () => {
    const target = document.getElementById(`product-${sessionSelect.value}`)
    target.classList.remove('hidden')
  }
  showSelectedSession()
  const sessionPrices = document.getElementsByClassName("session-price")
  sessionSelect.addEventListener('change',function() {
    [...sessionPrices].forEach(element => element.classList.add('hidden'));
    showSelectedSession()
  });
});
