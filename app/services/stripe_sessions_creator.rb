class StripeSessionsCreator
  CURRENCY = 'eur'.freeze
  LOCALE = 'fr'.freeze

  def initialize(customer_email:, line_items:, host:, metadata:)
    Stripe.api_key = ENV.fetch('STRIPE_PLATFORM_SECRET_KEY')
    @customer_email = customer_email
    @line_items = format_for_stripe(line_items)
    @host = host
    @metadata = metadata
  end

  def perform
    Stripe::Checkout::Session.create({
                                       customer_email: @customer_email,
                                       payment_method_types: ['card'],
                                       line_items: @line_items,
                                       mode: 'payment',
                                       success_url: Rails.application.routes.url_helpers.thank_you_url(host: @host),
                                       cancel_url: Rails.application.routes.url_helpers.faq_items_url(host: @host),
                                       locale: LOCALE,
                                       submit_type: 'pay',
                                       metadata: @metadata,
                                       payment_intent_data: {
                                         application_fee_amount: 123
                                       }
                                     }, { stripe_account: ENV.fetch('STRIPE_ACCOUNT_ID') })
    # Stripe::PaymentIntent.create(
    #   {
    #     # customer: @customer,
    #     payment_method_types: ['card'],
    #     # line_items: @line_items,
    #     amount: 100,
    #     currency: 'gbp',
    #     # mode: 'payment',
    #     # success_url: Rails.application.routes.url_helpers.thank_you_url(host: @host),
    #     # cancel_url: Rails.application.routes.url_helpers.faq_items_url(host: @host),
    #     # locale: LOCALE,
    #     # submit_type: 'pay',
    #     metadata: @metadata,
    #     application_fee_amount: 10
    #   },
    #   stripe_account: ENV.fetch('STRIPE_ACCOUNT_ID')
    # )
  end

  private

  def format_for_stripe(line_items)
    line_items.map do |line_item|
      {
        price_data: {
          currency: CURRENCY,
          product_data: {
            name: line_item[:product_name],
            images: line_item[:product_image_url].present? ? [line_item[:product_image_url]] : []
          },
          unit_amount: line_item[:amount]
        },
        quantity: line_item[:quantity]
      }
    end
  end
end
