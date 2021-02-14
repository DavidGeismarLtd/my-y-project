class StripeFindOrCreateCustomer
  include Countries

  def initialize(user)
    Stripe.api_key = ENV.fetch('STRIPE_ACCOUNT_SECRET_KEY')
    @user = user
  end

  def perform
    if @user.stripe_id.present?
      stripe_customer = Stripe::Customer.retrieve(@user.stripe_id)
    else
      stripe_customer = Stripe::Customer.create(
        email: @user.email,
        name: [
          @user.address.company_name,
          @user.address.first_name,
          @user.address.last_name
        ].compact.join(' '),
        address: {
          line1: @user.address.line_1,
          line2: @user.address.line_2,
          city: @user.address.city,
          country: country_to_code(@user.address.country),
          postal_code: @user.address.zipcode
        }
      )
      @user.update!(stripe_id: stripe_customer.id)
    end
    stripe_customer.id
  end

  class << self
    def perform(*args)
      new(*args).perform
    end
  end

  private

  def country_to_code(country)
    return COUNTRY_CODES[country.downcase] if country.present?

    'FR'
  end
end
