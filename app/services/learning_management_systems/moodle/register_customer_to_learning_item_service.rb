# frozen_string_literal: true

# Post successfull checkout
# user is created on 360Learning
# user is added to sessions and groups and 360Learning
module LearningManagementSystems
  module Moodle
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
      rescue MoodleRb::MoodleError => e
        send_registration_failure_email(e)
        raise e
      end

      private

      def create_registration!
        registration.save!

        moodle_enrolment = customer.account.moodle_client.enrolments.create(
          user_id: customer.lms_id,
          course_id: learning_item.lms_id
        )

        registration.add_user_to_learning_item_on_lms
      end

      def send_registration_failure_email(error)
        RegistrationFailureMailer.with(
          registration:,
          failure_reason: error.message
        ).recap.deliver
      end

      def registration
        @registration ||= Registration.new(
          registration_params
        )
      end

      def registration_params
        @registration_params = base_registration_params
        merge_payment_transaction_params! if payment_transaction
        @registration_params
      end

      def merge_payment_transaction_params!
        @registration_params.merge!(
          payment_transaction_id: payment_transaction.id
        )
      end

      def base_registration_params
        {
          access_status: 'granted',
          granted_at: DateTime.now,
          account: customer.account,
          user: customer,
          learning_item:,
          product:
        }
      end
    end
  end
end
