# frozen_string_literal: true

# This service is responsible for registering a learner on the LMS
# the logic responsible for actually calling each LMS is contained in the Registration model
# thus this is a generic service working for all LMSs
module LearningManagementSystems
  class RegisterLearnerToLearningItemService < ApplicationService
    class FullyBookedLearningItemError < StandardError; end
    attr_accessor :learner, :payment_transaction, :product, :learning_item, :organization_credit, :account

    def initialize(
      learner:,
      learning_item:,
      product:,
      payment_transaction: nil,
      organization_credit: nil
    )
      self.learner = learner
      self.account = learner.account
      self.payment_transaction = payment_transaction
      self.organization_credit = organization_credit
      self.product = product
      self.learning_item = learning_item
      super()
    end

    def call
      ActiveRecord::Base.transaction do
        create_registration!
      end
    rescue FullyBookedLearningItemError => e
      refund_learner!
    rescue ::RiseUp::ExpiredTokenError => e
      account.global_config.update(rise_up_access_token_details: nil)
      LearningManagementSystems::RiseUp::ClientService.call(global_config: account.global_config)
      call
      # rescue *rescued_lms_api_errors => e
      #   send_registration_failure_email(e)
      #   raise e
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
      # binding.pry
      registration.add_user_to_learning_item_on_lms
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
      merge_subscription_params! if paid_subscription?
      @registration_params
    end

    def merge_payment_transaction_params!
      @registration_params.merge!(
        payment_transaction_id: payment_transaction.id
      )
    end

    def merge_subscription_params!
      @registration_params.merge!(
        stripe_subscription_id: payment_transaction.stripe_checkout_session['subscription']
      )
    end

    def paid_subscription?
      payment_transaction && payment_transaction.stripe_checkout_session['subscription']
    end

    def base_registration_params
      {
        access_status: 'granted',
        granted_at: DateTime.now,
        account:,
        user: learner,
        learning_item:,
        organization_credit:,
        product:
      }
    end
  end
end
