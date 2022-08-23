class StripeFindOrCreateCustomerService < ApplicationService
  include StripeSupport
  attr_accessor(
    :user,
    :account
  )

  def initialize(user, stripe_payment_mode)
    Stripe.api_key = stripe_platform_secret_key(user.account, stripe_payment_mode)
    self.user = user
    self.account = @user.account
    super()
  end

  def call
    update_user_with_stripe_customer!
    stripe_customer.id
  end

  protected

  def update_user_with_stripe_customer!
    user.update!(
      stripe_id: stripe_customer.id
    )
  end

  def stripe_customer
    @stripe_customer ||= find_or_create_stripe_customer
  end

  def find_or_create_stripe_customer
    if user.stripe_id.present?
      retrieve_stripe_customer
    else
      create_stripe_customer
    end
  end

  def create_stripe_customer
    Stripe::Customer.create(
      stripe_customer_params,
      stripe_account_header
    )
  end

  def retrieve_stripe_customer
    Stripe::Customer.retrieve(
      user.stripe_id,
      stripe_account_header
    )
  end

  def stripe_customer_params
    {
      email: user.email,
      name: user.full_name
    }
  end

  def stripe_account_header
    {
      stripe_account: account.stripe_account['id']
    }
  end
end
