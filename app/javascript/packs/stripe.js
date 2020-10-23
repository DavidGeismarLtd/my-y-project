import axios from 'axios';

document.addEventListener("turbolinks:load", () => {
  const stripe = Stripe('pk_test_51HHTOeLOOcXKYfRYr0wDJI2NbGvCPsOyDIV1FJ3Ah4DkM1yAKS3Cd9VDTdfd5UaTkBSifD9aRlxuL84DYDSYh8QU00pPa3uNPU');

  const checkoutButtons = document.getElementsByClassName('checkout-button');

  const redirectToCheckout = (response) => {
    const session = response.data
    return stripe.redirectToCheckout({ sessionId: session.id });
  }

  const createStripeSession = (event) => {
    event.preventDefault()
    axios.post(
      '/stripe_sessions',
      {
        programId: event.currentTarget.dataset.programId
      },
      {
        headers: {
          "Content-Type": "application/json"
        }
      }
    )
    .then(redirectToCheckout)
    .catch( error =>  console.log(error));
  }

  [...checkoutButtons].forEach((button) => {
    button.addEventListener('click', createStripeSession);
  })
});
