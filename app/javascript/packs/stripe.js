document.addEventListener("DOMContentLoaded", () => {
  window.redirectToCheckout = (pk, connectedAccount, sessionId) => {
    return Stripe(pk, connectedAccount).redirectToCheckout({ sessionId })
  }
});
