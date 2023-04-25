module StripeSupport
  def stripe_headers(account:, checkout_session: nil, requested_mode: nil)
    Stripe::ConstructHeadersService.call(
      account:,
      checkout_session:,
      requested_mode:
    )
  end
end
