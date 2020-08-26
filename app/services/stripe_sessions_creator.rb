class StripeSessionsCreator

  def initialize(product_name:, product_image_url:, amount:, quantity:, host:)
    Stripe.api_key = ENV.fetch('STRIPE_SECRET_KEY')
    @product_name = product_name
    @product_image_url = product_image_url
    @amount = amount
    @quantity = quantity
    @host = host
  end

  def perform
    Stripe::Checkout::Session.create(
      payment_method_types: ['card'],
      billing_address_collection: 'required',
      line_items: [{
        price_data: {
          currency: 'eur',
          product_data: {
            name: @product_name,
            images: [@product_image_url]
          },
          unit_amount: @amount,
        },
        quantity: @quantity,
      }],
      mode: 'payment',
      success_url: Rails.application.routes.url_helpers.thank_you_url(host: @host),
      cancel_url: Rails.application.routes.url_helpers.root_url(host: @host),
      locale: 'fr',
      submit_type: 'pay'
    )
  end
end
