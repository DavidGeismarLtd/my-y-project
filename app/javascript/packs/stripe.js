const stripe = Stripe('pk_test_51HHTOeLOOcXKYfRYr0wDJI2NbGvCPsOyDIV1FJ3Ah4DkM1yAKS3Cd9VDTdfd5UaTkBSifD9aRlxuL84DYDSYh8QU00pPa3uNPU');

const checkoutButton = document.getElementById('checkout-button');

checkoutButton.addEventListener('click', function() {
  fetch('/stripe_sessions', {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json'
      },
      body: JSON.stringify({
        trainingId: checkoutButton.dataset.trainingId
      })
    })
    .then((response) => {
      return response.json()
    }).then((session) => {
      return stripe.redirectToCheckout({ sessionId: session.id });
     })
    .then(function (result) {
      console.log(`result.error.message`);
    }).catch(function(error) {
      console.error('Error:', error);
    });
});
