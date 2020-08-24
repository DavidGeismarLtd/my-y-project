class StripeSessionsCreator

  def initialize(product_name, amount, quantity, host)
    Stripe.api_key = 'sk_test_51HHTOeLOOcXKYfRYJKdj2o8nbXsSG69LIcCP1h45YAtc3JhjF6r06V6lIElgL8HqbcnYj30zWFEhqzKKalJPXQDY00Shd0wwqh'
    @session = Stripe::Checkout::Session.create(
      payment_method_types: ['card'],
      line_items: [{
        price_data: {
          currency: 'eur',
          product_data: {
            name: product_name,
          },
          unit_amount: amount,
        },
        quantity: quantity,
      }],
      mode: 'payment',
      success_url: Rails.application.routes.url_helpers.thank_you_url(host: host),
      cancel_url: Rails.application.routes.url_helpers.root_url(host: host),
      locale: 'fr',
      submit_type: 'pay'
    )
  end

  def perform
    @session
  end
  # Set your secret key. Remember to switch to your live secret key in production!
  # See your keys here: https://dashboard.stripe.com/account/apikeys

end
