# frozen_string_literal: true

# This service is responsible for registering a learner on the LMS
# the logic responsible for actually calling each LMS is contained in the Registration model
# thus this is a generic service working for all LMSs
module LearningManagementSystems
  class RegisterLearnerToLearningItemService < ApplicationService
    class FullyBookedLearningItemError < StandardError; end
    attr_accessor :learner, :payment_transaction, :product, :learning_item, :organization_credit, :account,
                  :subscription, :rationale, :invoice, :registration_request

    def initialize(
      learner:,
      learning_item:,
      product:,
      payment_transaction: nil,
      organization_credit: nil,
      subscription: nil,
      rationale: 'item_purchased',
      registration_request: nil,
      invoice: nil
    )
      self.learner = learner
      self.account = learner.account
      self.payment_transaction = payment_transaction
      self.organization_credit = organization_credit
      self.product = product
      self.learning_item = learning_item
      self.subscription = subscription
      self.registration_request = registration_request
      self.rationale = rationale
      self.invoice = invoice
      super()
    end

    def call
      ActiveRecord::Base.transaction do
        create_registration!
      end
      if product.product_access_period_in_days&.positive? && account.lms_type_rise_up?
        ::LearningManagementSystems::RiseUp::UpdateUserSuspendDateService.call(
          user: learner,
          product_access_period_in_days: product.product_access_period_in_days,
          activation_date: product.activation_date
        )
      end
      broadcast_registration_for_payment_transaction if registration.payment_transaction
    rescue FullyBookedLearningItemError => e
      refund_learner!
    rescue *rescued_lms_api_errors => e
      send_registration_failure_email(e)
      Sentry.capture_exception(e)
      raise e
    end

    private

    def rescued_lms_api_errors
      [
        ::Learning360::ApiResponseError,
        ::MoodleRb::MoodleError,
        ::RiseUp::ApiResponseError
      ]
    end

    def create_registration!
      registration.save!
      if registration.is_for_a_fully_booked_learning_item?
        raise FullyBookedLearningItemError.new(
          registration:
        )
      end
      update_organization_credit if valid_organization_credit
      Rails.logger.info "In RegisterLearnerToLearningItemService#create_registration!"
      Rails.logger.info("Registration -> #{registration.inspect}")
      Rails.logger.info "Registration rationale: #{rationale}"
      registration.grant_access!(stripe_event: payment_transaction&.stripe_event, rationale:)
    end

    def broadcast_registration_for_payment_transaction
      Turbo::StreamsChannel.broadcast_replace_to(
        "payment_transaction_#{transaction_reference}",
        target: "registration_created_#{transaction_reference}",
        partial: 'static_pages/link_to_learning_item',
        locals: { registration: }
      )
    end

    def transaction_reference
      @transaction_reference ||= if account.payment_processor_stripe?
                                   payment_transaction.stripe_checkout_session['id']
                                 elsif account.payment_processor_paystack?
                                   payment_transaction.paystack_data['reference']
                                 end
    end

    def send_registration_failure_email(error)
      RegistrationFailureMailer.with(
        registration:,
        failure_reason: error.message
      ).recap.deliver
    end

    def refund_learner!
      Stripe::RefundProductService.call(
        payment_transaction:,
        product:,
        learning_item:,
        user: learner
      )
    end

    def update_organization_credit
      valid_organization_credit.update(
        status: 'used',
        used_at: Time.now
      )
    end

    def registration
      @registration ||= Registration.new(
        registration_params
      )
    end

    def valid_organization_credit
      @valid_organization_credit ||= OrganizationCredit.find_by(id: @organization_credit_id)
    end

    def registration_params
      @registration_params = base_registration_params
      merge_payment_transaction_params! if payment_transaction
      merge_subscription_params! if subscription
      merge_invoice_params! if invoice
      @registration_params
    end

    def merge_payment_transaction_params!
      @registration_params.merge!(
        payment_transaction_id: payment_transaction.id
      )
    end

    def merge_invoice_params!
      @registration_params.merge!(
        invoice_id: invoice.id
      )
    end

    def merge_subscription_params!
      @registration_params.merge!(
        subscription_id: subscription.id
      )
    end

    def base_registration_params
      {
        access_status: 'granted',
        last_granted_at: DateTime.now,
        account:,
        user: learner,
        learning_item:,
        organization_credit:,
        registration_request:,
        product:
      }
    end
  end
end
