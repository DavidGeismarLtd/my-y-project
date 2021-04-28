class StripeSessionsCreator
  CURRENCY = 'eur'.freeze
  LOCALE = 'fr'.freeze

  def initialize(line_items:, host:, metadata:, account:, user_email:)
    Stripe.api_key = ENV.fetch('STRIPE_PLATFORM_SECRET_KEY')
    @line_items = format_for_stripe(line_items)
    @host = host
    @user_email = user_email
    @metadata = metadata
    @account = account
  end

  def perform
    Stripe::Checkout::Session.create({
                                       customer_email: @user_email,
                                       payment_method_types: ['card'],
                                       line_items: @line_items,
                                       mode: 'payment',
                                       success_url: Rails.application.routes.url_helpers.thank_you_url(host: @host),
                                       cancel_url: cancel_url,
                                       locale: LOCALE,
                                       submit_type: 'pay',
                                       metadata: @metadata,
                                       payment_intent_data: {
                                         application_fee_amount: ApplicationFeeCalculator.call(
                                           @account.current_month_revenue,
                                           total_amount
                                         )
                                       }
                                     }, { stripe_account: @account.stripe_account['id'] })
  end

  private

  def cancel_url
    program = Product.find(@metadata[:product_ids]).item
    Rails.application.routes.url_helpers.program_url(program.id, host: @host)
  end

  def total_amount
    @line_items.reduce(0) do |total, item|
      total + item[:price_data][:unit_amount] * item[:quantity]
    end
  end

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
