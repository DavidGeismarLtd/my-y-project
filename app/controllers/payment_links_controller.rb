class PaymentLinksController < ApplicationController
  skip_before_action :authenticate_user!
  def show
    payment_link = PaymentLink.find(params[:id])
    #remainder_to_pay_cents
    stripe_session = Stripe::CreateCheckoutSessionFromPaymentLinkService.call(
      payment_link:,
      stripe_payment_mode: "test",
      
    )
    redirect_to stripe_session.url, allow_other_host: true
  end
end
