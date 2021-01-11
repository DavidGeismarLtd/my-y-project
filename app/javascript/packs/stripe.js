document.addEventListener("turbolinks:load", () => {
  window.redirectToCheckout = (pk, sessionId) => {
    return Stripe(pk).redirectToCheckout({ sessionId })
  }
});
