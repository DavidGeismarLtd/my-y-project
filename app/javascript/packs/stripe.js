document.addEventListener("turbolinks:load", () => {
  window.redirectToCheckout = (pk, connectedAccount, sessionId) => {
    return Stripe(pk, connectedAccount).redirectToCheckout({ sessionId })
  }
});
