class StripeSessionsCreator
  def initialize(account, options = {})
    Stripe.api_key = ENV.fetch('STRIPE_PLATFORM_SECRET_KEY')
    @options = options
    @account = account
    @tax_rate_ids = Stripe::TaxRate.list(
      { active: true },
      { stripe_account: account.stripe_account['id'] }
    )['data'].map { |tax_rate| tax_rate['id'] }
    @formatted_items = format_for_stripe(@options[:line_items])
  end

  def perform
    Stripe::Checkout::Session.create({
                                       customer_email: @options[:user_email],
                                       payment_method_types: ['card'],
                                       line_items: @formatted_items,
                                       mode: 'payment',
                                       success_url: success_url,
                                       cancel_url: cancel_url,
                                       locale: @account.global_config.locale,
                                       submit_type: 'pay',
                                       metadata: @options[:metadata],
                                       payment_intent_data: {
                                         application_fee_amount: ApplicationFeeCalculator.call(
                                           @account,
                                           total_amount
                                         )
                                       }
                                     }, { stripe_account: @account.stripe_account['id'] })
  end

  private

  def success_url
    Rails
      .application
      .routes
      .url_helpers
      .thank_you_url(
        host: @options[:host]
      )
  end

  def cancel_url
    program = Product.find(@options[:metadata][:product_ids]).item
    Rails.application.routes.url_helpers.program_url(program.id, host: @options[:host])
  end

  def total_amount
    @formatted_items.reduce(0) do |total, item|
      total + item[:price_data][:unit_amount] * item[:quantity]
    end
  end

  def format_for_stripe(line_items)
    line_items.map do |line_item|
      {
        price_data: {
          currency: @options[:currency],
          product_data: {
            name: line_item[:product_name],
            images: line_item[:product_image_url].present? ? [line_item[:product_image_url]] : []
          },
          unit_amount: line_item[:amount]
        },
        dynamic_tax_rates: @tax_rate_ids,
        quantity: line_item[:quantity]
      }
    end
  end

  def set_stripe_api_mode(account)
    env_var = account.stripe_mode_test? ? 'STRIPE_PLATFORM_TEST_SECRET_KEY' : 'STRIPE_PLATFORM_SECRET_KEY'
    Stripe.api_key = ENV.fetch(env_var)
  end
end
