# frozen_string_literal: true

module IndividualLearners
  # products_learning_items = { product_id:, learning_item_id:}
  class CreateAndRegisterCustomerToLearningItemsService < ApplicationService
    attr_accessor(
      :customer,
      :products_learning_items,
      :locale,
      :payment_transaction,
      :account
    )

    def initialize(
      customer:,
      products_learning_items:,
      payment_transaction: nil,
      locale: 'fr'
    )
      self.customer = customer
      self.account = customer.account
      self.products_learning_items = products_learning_items
      self.locale = locale
      self.payment_transaction = payment_transaction
      super()
    end

    def call
      find_or_create_user_on_lms
      perform_custom_account_actions
      register_customer_to_learning_items
    end

    private

    def register_customer_to_learning_items
      RegisterCustomerToLearningItemsService.call(
        customer:,
        products_learning_items:,
        payment_transaction:
      )
    end

    def perform_custom_account_actions
      return unless CustomActions::OnLmsUserCreation.const_defined?(account.name.underscore.classify)

      CustomActions::OnLmsUserCreation.const_get(account.name.classify).call(user:, payment_transaction:)
    rescue StandardError => e
      Sentry.capture_exception(e)
    end

    def find_or_create_user_on_lms
      case account.lms_type
      when 'moodle'
        LearningManagementSystems::Moodle::FindOrCreateUserService.call(user: customer)
      when 'three_sixty_learning'
        LearningManagementSystems::ThreeSixtyLearning::FindOrCreateUserService.call(
          user: customer,
          groups:,
          locale:,
          payment_transaction:
        )
      end
    end

    def groups
      @groups ||= FindGroupAutomationsService.call(products)
    end

    def products
      Product.where(id: products_learning_items.pluck(:product_id))
    end

    def learning_items
      GlobalID::Locator.locate_many products_learning_items.pluck(:learning_item_global_id)
    end
  end
end
