# frozen_string_literal: true

# Post successfull checkout
# user is created on 360Learning
# user is added to sessions and groups and 360Learning
module LearningManagementSystems
  module ThreeSixtyLearning
    class RegisterCustomerToLearningItemService < ApplicationService
      class FullyBookedSessionError < StandardError; end
      attr_accessor :customer, :payment_transaction, :product, :learning_item, :organization_credit

      def initialize(
        customer:,
        learning_item:,
        product:,
        payment_transaction: nil,
        organization_credit: nil
      )
        self.customer = customer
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
        update_learner_deactivation_date_on_lms(product) if product.user_deactivation_period_in_days
      rescue Registrations::FullyBookedSessionError
        refund_customer!
      rescue Learning360::ApiResponseError => e
        send_registration_failure_email(e)
        raise e
      end

      private

      def deactivation_date(product)
        (Date.today + product.user_deactivation_period_in_days.days).strftime('%Y-%m-%d')
      end

      def update_learner_deactivation_date_on_lms(product)
        customer.account.lms_client.update_user(
          customer.lms_id,
          toDeactivateAt: deactivation_date(product)
        )
      end

      def create_registration!
        registration.save!
        if registration.learning_item.is_a?(::ThreeSixtyLearning::Session) && registration.session.fully_booked_on_lms?
          raise Registrations::FullyBookedSessionError.new(
            registration:
          )
        end
        update_organization_credit if valid_organization_credit
        registration.add_user_to_learning_item_on_lms
      end

      def send_registration_failure_email(error)
        RegistrationFailureMailer.with(
          registration:,
          failure_reason: error.message
        ).recap.deliver
      end

      def refund_customer!
        Stripe::RefundProductService.call(
          payment_transaction:,
          product:,
          learning_item:,
          user: customer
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
          account: customer.account,
          user: customer,
          learning_item: learning_item_for_registration,
          organization_credit:,
          product:
        }
      end

      # if product is linked to a program we fetch
      # the most recent open_for_registration_session
      def learning_item_for_registration
        # TO DO REMOVE THIS WE SHOULD
        # ALWAYS HAVE A SESSION PROVIDED BEFORE CHECKOUT
        # return product.next_open_for_registrations_session if product.automatic_session_selection

        learning_item
      end
    end
  end
end
