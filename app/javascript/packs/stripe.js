import axios from 'axios';

const stripe = Stripe('pk_test_51HHTOeLOOcXKYfRYr0wDJI2NbGvCPsOyDIV1FJ3Ah4DkM1yAKS3Cd9VDTdfd5UaTkBSifD9aRlxuL84DYDSYh8QU00pPa3uNPU');

const checkoutButton = document.getElementById('checkout-button');

checkoutButton.addEventListener('click', function() {

  axios.post('/stripe_sessions', {
    trainingId: checkoutButton.dataset.trainingId
  }, {
    headers: {
      "Content-Type": "application/json"
    }
  }
  )
  .then(function (response) {
    const session = response.data
    return stripe.redirectToCheckout({ sessionId: session.id });
  })
  .catch(function (error) {
    console.log(error);
  });
});
