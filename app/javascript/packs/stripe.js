import axios from 'axios';

document.addEventListener("turbolinks:load", () => {
  const checkoutButton = document.getElementById('checkout-button');
  const stripe = Stripe(checkoutButton.dataset.stripePk);


  const redirectToCheckout = () => {
    return stripe.redirectToCheckout({ sessionId: checkoutButton.dataset.stripeSessionId });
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
    .catch( (error) =>  {
      console.log(error)
    });
  }

  checkoutButton.addEventListener('click', redirectToCheckout);
});
