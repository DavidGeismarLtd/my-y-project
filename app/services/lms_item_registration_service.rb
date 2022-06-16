# frozen_string_literal: true

# Post successfull checkout
# user is created on 360Learning
# user is added to sessions and groups and 360Learning
class LmsItemRegistrationService < ApplicationService
  def initialize(user_id:, learning_item_global_id:, product_id:, payment_transaction_id:)
    @user = User.find(user_id)
    @payment_transaction = PaymentTransaction.find_by(id: payment_transaction_id)
    @product = Product.find(product_id)
    @learning_item = GlobalID::Locator.locate learning_item_global_id
  end

  def call
    ActiveRecord::Base.transaction do
      registration = Registration.new(
        registration_params
      )
      registration.access_status = 'granted'
      registration.granted_at = DateTime.now
      registration.save!
      registration.add_user_to_learning_item_on_lms
    end
    # add rescue here to send email to admin in case of problem
  end

  def registration_params
    unless @payment_transaction && @payment_transaction.stripe_checkout_session['subscription']
      return base_registration_params
    end

    base_registration_params.merge(
      stripe_subscription_id: @payment_transaction.stripe_checkout_session['subscription']
    )
  end

  def base_registration_params
    {
      account: @user.account,
      user: @user,
      learning_item: @learning_item,
      product: @product,
      payment_transaction: @payment_transaction
    }
  end
end
