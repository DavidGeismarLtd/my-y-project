# frozen_string_literal: true

# Post successfull checkout
# user is created on 360Learning
# user is added to sessions and groups and 360Learning
class LmsItemRegistrationService < ApplicationService
  class FullyBookedSessionError < StandardError; end
  attr_accessor :user, :payment_transaction, :product, :learning_item, :organization_credit
  def initialize(user:, learning_item_global_id:, product_id:, payment_transaction:, organization_credit:)
    self.user = user
    self.payment_transaction = payment_transaction
    self.organization_credit = organization_credit
    self.product = Product.find(product_id)
    self.learning_item = GlobalID::Locator.locate learning_item_global_id
    super()
  end
  # def save
  #   process!
  #   errors.none?
  # end

  def call
    ActiveRecord::Base.transaction do
      create_registration!
    end
  rescue Registrations::FullyBookedSessionError
    refund_customer!
  rescue Learning360::ApiResponseError => e
    send_registration_failure_email(e)
    raise e
  end

  private

  def send_registration_failure_email(error)
    RegistrationFailureMailer.with(
      registration: registration,
      failure_reason: error.message
    ).recap.deliver
  end

  def refund_customer!
    Stripe::RefundProductService.call(
      payment_transaction_id: payment_transaction.id,
      product_id: product.id,
      learning_item_global_id: learning_item.to_global_id.to_s,
      user_id: user.id
    )
  end

  def create_registration!
    # raise Learning360::ApiResponseError, 'program_session_finished'
    registration.save!
    if registration.learning_item.is_a?(Session) && registration.session.fully_booked_on_lms?
      raise Registrations::FullyBookedSessionError.new(
        registration: registration
      )
    end
    if valid_organization_credit
        valid_organization_credit.update(
          status: 'used',
          used_at: Time.now
        )
      end
    registration.add_user_to_learning_item_on_lms
  end

  def registration
    @registration ||= Registration.new(
      registration_params
    )
  end

  private

  def valid_organization_credit
    @valid_organization_credit ||= OrganizationCredit.find_by(id: @organization_credit_id)
  end

  def product
    @product ||= Product.find(@product_id)
  end

  def user
    @user ||= User.find(@user_id)
  end

  def payment_transaction
    @payment_transaction ||= PaymentTransaction.find_by(id: @payment_transaction_id)
  end

  def learning_item
    @learning_item ||= GlobalID::Locator.locate @learning_item_global_id
  end

  def registration_params
    final_registration_params = base_registration_params
    if payment_transaction
      final_registration_params.merge!(
        payment_transaction_id: payment_transaction.id
      )
    end
    if paid_subscription?
      final_registration_params.merge!(
        stripe_subscription_id: payment_transaction.stripe_checkout_session['subscription']
      )
    end
    final_registration_params
  end

  def paid_subscription?
    payment_transaction && payment_transaction.stripe_checkout_session['subscription']
  end

  def base_registration_params
    {
      access_status: 'granted',
      granted_at: DateTime.now,
      account: user.account,
      user: user,
      learning_item: learning_item_for_registration,
      organization_credit: organization_credit,
      product: product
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
