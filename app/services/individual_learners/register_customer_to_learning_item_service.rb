# frozen_string_literal: true

module IndividualLearners
  # Post successfull checkout
  # user is created on 360Learning
  # user is added to sessions and groups and 360Learning
  class RegisterCustomerToLearningItemService < ApplicationService
    # include ActiveModel::Model
    # attr_accessor :user_id, :learning_item_global_id, :product_id, :payment_transaction_id, :organization_credit_id

    def initialize(customer_id:, learning_item_global_id:, product_id:, payment_transaction_id:)
      @customer_id = customer_id
      @learning_item_global_id = learning_item_global_id
      @product_id = product_id
      @payment_transaction_id = payment_transaction_id
    end
    # def save
    #   process!
    #   errors.none?
    # end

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
      # rescue StandardError => error
      #   errors.add(:base, "Failed to register #{user.full_name} to #{learning_item.title} - #{error.message}")
    end

    private

    def product
      @product ||= Product.find(@product_id)
    end

    def customer
      @customer ||= Customer.find(@customer_id)
    end

    def payment_transaction
      @payment_transaction ||= PaymentTransaction.find_by(id: @payment_transaction_id)
    end

    def learning_item
      @learning_item ||= GlobalID::Locator.locate @learning_item_global_id
    end

    def registration_params
      if payment_transaction&.stripe_checkout_session.try(:[], 'subscription')
        return base_registration_params.merge(
          stripe_subscription_id: payment_transaction.stripe_checkout_session['subscription']
        )
      end

      base_registration_params
    end

    def base_registration_params
      {
        account: customer.account,
        user: customer,
        learning_item: learning_item,
        product: product,
        payment_transaction: payment_transaction
      }
    end
  end
end
