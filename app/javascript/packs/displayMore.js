const initDisplayMore = () => {
  const query = new URLSearchParams(window.location.search);
  const cat = query.get('cat');
  const categoryIsDpc = cat === 'dpc'
  if (!categoryIsDpc) return null;
  const target = document.getElementById('displayMoreTarget');
  const displayMoreTrigger = document.getElementById('displayMoreTrigger');
  const displayLessTrigger = document.getElementById('displayLessTrigger');
  displayMoreTrigger.addEventListener('click', () => {
    target.classList.remove('hidden');
    displayLessTrigger.classList.remove('hidden');
    displayMoreTrigger.classList.add('hidden');
  });
  displayLessTrigger.addEventListener('click', () => {
    target.classList.add('hidden');
    displayMoreTrigger.classList.remove('hidden');
    displayLessTrigger.classList.add('hidden');
  });
}

document.addEventListener("turbolinks:load", function(event) {
  initDisplayMore();
});
