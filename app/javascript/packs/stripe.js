import axios from 'axios';

document.addEventListener("turbolinks:load", () => {
  const stripe = Stripe('pk_test_51HMWn2DBfJBeJQkDhJzEQGegAtd1M7X3RrAsyvuRrZqG5zYVn7U4OcUJuai9OOXqa2nlLSp9jqTCWw13L6ZlSPEX00nAUTnXfH');

  const checkoutButton = document.getElementById('checkout-button');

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
