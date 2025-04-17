# frozen_string_literal: true

module IndividualLearners
  # products_learning_items = { product_id:, learning_item_id:}
  class CreateAndRegisterLearnerToLearningItemsService < ApplicationService
    attr_accessor(
      :learner,
      :products_learning_items,
      :locale,
      :payment_transaction,
      :account,
      :subscription,
      :invoice,
      :registration_request,
      :rationale
    )

    def initialize(
      learner:,
      products_learning_items:,
      payment_transaction: nil,
      locale: 'fr',
      subscription: nil,
      invoice: nil,
      registration_request: nil,
      rationale: 'item_purchased'
    )
      self.learner = learner
      self.account = learner.account
      self.products_learning_items = products_learning_items
      self.locale = locale
      self.payment_transaction = payment_transaction
      self.subscription = subscription
      self.invoice = invoice
      self.registration_request = registration_request
      self.rationale = rationale
      super()
    end

    def call
      return if account.lms_type_no_lms?

      find_or_create_user_on_lms
      perform_custom_account_actions
      register_customer_to_learning_items
    end

    private

    def register_customer_to_learning_items
      Rails.logger.info("In CreateAndRegisterLearnerToLearningItemsService#register_customer_to_learning_items")
      Rails.logger.info "Registration rationale: #{rationale}"
      ::IndividualLearners::RegisterLearnerToLearningItemsService.call(
        learner:,
        products_learning_items:,
        payment_transaction:,
        subscription:,
        registration_request:,
        invoice:,
        rationale:
      )
    end

    def perform_custom_account_actions
      return unless CustomActions::OnLmsUserCreation.const_defined?(account.name.underscore.classify)

      CustomActions::OnLmsUserCreation.const_get(account.name.classify).call(user: learner, payment_transaction:,
                                                                             invoice:)
    rescue StandardError => e
      Sentry.capture_exception(e)
    end

    def find_or_create_user_on_lms
      ::LearningManagementSystems::FindOrCreateUserService.call(
        user: learner,
        groups:,
        locale:,
        user_activation_date:,
      )
    end

    def user_activation_date
      Users::ComputeActivationDateService.call(products: products).call
    end

    def groups
      @groups ||= FindGroupAutomationsService.call(
        products,
        account
      )
    end

    def products
      Product.where(id: products_learning_items.pluck(:product_id))
    end

    def learning_items
      GlobalID::Locator.locate_many products_learning_items.pluck(:learning_item_global_id)
    end
  end
end
