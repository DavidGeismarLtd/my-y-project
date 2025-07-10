# frozen_string_literal: true

module IndividualLearners
  class LearningItemNotFoundError < StandardError; end
  class ProductNotFoundError < StandardError; end

  class RegisterLearnerToLearningItemsService < ApplicationService
    attr_accessor :products_learning_items, :learner, :payment_transaction, :organization_credit, :account,
                  :subscription, :invoice, :registration_request, :rationale

    # products {learning_item_global_id, product_id}
    def initialize(products_learning_items:, learner:, payment_transaction: nil, organization_credit: nil,
                   subscription: nil, invoice: nil, registration_request: nil, rationale: 'item_purchased')
      self.learner = learner
      self.account = learner.account
      self.products_learning_items = products_learning_items
      self.payment_transaction = payment_transaction
      self.organization_credit = organization_credit
      self.subscription = subscription
      self.registration_request = registration_request
      self.invoice = invoice
      self.rationale = rationale
      super()
    end

    def call
      ActsAsTenant.without_tenant do
        products_learning_items.each do |product_learning_item|
          unless product_learning_item.is_a?(ActiveSupport::HashWithIndifferentAccess)
            product_learning_item.symbolize_keys!
          end
          product_learning_item.with_indifferent_access
          product = Product.find_by(id: product_learning_item[:product_id])
          learning_item = GlobalID::Locator.locate product_learning_item[:learning_item_global_id]
          #   unless product
          #     raise ProductNotFoundError,
          #           "Product with id #{product_learning_item[:product_id]} not found for account #{account.id}"
          #   end
          #   unless learning_item
          #     raise LearningItemNotFoundError,
          #           "Learning item with id #{product_learning_item[:learning_item_global_id]} not found for account #{account.id}"
          #   end
          register_user_to_learning_item!(product, learning_item)
          # rescue ProductNotFoundError, LearningItemNotFoundError => e
          #   Sentry.capture_exception(e)
        end
      end
    end

    private

    def register_user_to_learning_item!(product, learning_item)
      Rails.logger.info("In RegisterLearnerToLearningItemsService#register_user_to_learning_item!")
      Rails.logger.info "Registration rationale: #{rationale}"
      LearningManagementSystems::RegisterLearnerToLearningItemService.call(
        learner:,
        learning_item:,
        product:,
        payment_transaction:,
        organization_credit:,
        subscription:,
        registration_request:,
        invoice:,
        rationale:
      )
    end
  end
end

# no group, user is added to the default_group
# groups, user is added to the groups and not the default group
# session or programs can be associated to groups in Yunoo
# a group can also be associated to a product
# in any case on user creation, user should be created in his group
