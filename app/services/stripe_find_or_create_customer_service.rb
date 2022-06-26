class StripeFindOrCreateCustomerService < ApplicationService
  include StripeSupport

  def initialize(user)
    Stripe.api_key = stripe_platform_secret_key(user.account)
    @user = user
    @account = @user.account
  end

  def call
    if @user.stripe_id.present?
      stripe_customer = Stripe::Customer.retrieve(
        @user.stripe_id,
        { stripe_account: @account.stripe_account['id'] }
      )
    else
      stripe_customer = Stripe::Customer.create({
                                                  email: @user.email,
                                                  name: @user.full_name
                                                },
                                                {
                                                  stripe_account: @account.stripe_account['id']
                                                })
      @user.update!(stripe_id: stripe_customer.id)
    end
    stripe_customer.id
  end
end
