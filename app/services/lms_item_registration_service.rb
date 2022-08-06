# frozen_string_literal: true

# Post successfull checkout
# user is created on 360Learning
# user is added to sessions and groups and 360Learning
class LmsItemRegistrationService < ApplicationService
  class FullyBookedSessionError < StandardError; end
  attr_accessor :user, :learning_item, :product, :payment_transaction

  def initialize(user_id:, learning_item_global_id:, product_id:, payment_transaction_id:)
    self.user = User.find(user_id)
    self.payment_transaction = PaymentTransaction.find_by(id: payment_transaction_id)
    self.product = Product.find(product_id)
    self.learning_item = GlobalID::Locator.locate learning_item_global_id
    super()
  end

  def call
    ActiveRecord::Base.transaction do
      create_registration!
    end
  rescue Registrations::FullyBookedSessionError
    refund_customer
  end

  protected

  def refund_customer
    Stripe::RefundProductService.call(
      payment_transaction_id: payment_transaction.id,
      product_id: registration.product.id,
      learning_item_global_id: registration.learning_item.to_global_id.to_s,
      user_id: user.id
    )
  end

  def create_registration!
    registration.save!
    if registration.learning_item.is_a?(Session) && registration.session.fully_booked_on_lms?
      raise Registrations::FullyBookedSessionError.new(
        registration: registration
      )
    end
    registration.add_user_to_learning_item_on_lms
  end

  def registration
    @registration ||= Registration.new(
      registration_params
    )
  end

  def registration_params
    unless payment_transaction && payment_transaction.stripe_checkout_session['subscription']
      return base_registration_params
    end

    base_registration_params.merge(
      stripe_subscription_id: payment_transaction.stripe_checkout_session['subscription']
    )
  end

  def base_registration_params
    {
      access_status: 'granted',
      granted_at: DateTime.now,
      account: user.account,
      user: user,
      learning_item: learning_item_for_registration,
      product: product,
      payment_transaction: payment_transaction
    }
  end

  # if product is linked to a program we fetch
  # the most recent open_for_registration_session
  def learning_item_for_registration
    if product&.program&.session_subscription_mode_unique?
      product.program.open_for_registrations_session
    else
      learning_item
    end
  end
end
