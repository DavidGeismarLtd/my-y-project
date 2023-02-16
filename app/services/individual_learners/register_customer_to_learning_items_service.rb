# frozen_string_literal: true

module IndividualLearners
  class RegisterCustomerToLearningItemsService < ApplicationService
    attr_accessor :products_learning_items, :customer, :payment_transaction, :organization_credit, :account

    # products {learning_item_global_id, product_id}
    def initialize(products_learning_items:, customer:, payment_transaction: nil, organization_credit: nil)
      self.customer = customer
      self.account = customer.account
      self.products_learning_items = products_learning_items
      self.payment_transaction = payment_transaction
      self.organization_credit = organization_credit
      super()
    end

    def call
      products_learning_items.each do |product_learning_item|
        product = Product.find(product_learning_item[:product_id])
        learning_item = GlobalID::Locator.locate product_learning_item[:learning_item_global_id]
        register_user_to_learning_item!(product, learning_item)

        next unless product.user_deactivation_period_in_days

        update_learner_deactivation_date_on_lms(product)
      end
    end

    private

    def update_learner_deactivation_date_on_lms(product)
      customer.account.lms_client.update_user(
        customer.learning_360_id,
        toDeactivateAt: deactivation_date(product)
      )
    end

    def register_user_to_learning_item!(product, learning_item)
      case account.lms_type
      when 'moodle'
        register_customer_to_course_on_moodle(product, learning_item)
      when 'three_sixty_learning'
        register_customer_to_learning_item_on_three_sixty(product, learning_item)
      end
    end

    def register_customer_to_course_on_moodle(product, learning_item)
      LearningManagementSystems::Moodle::RegisterCustomerToLearningItemService.call(
        customer:,
        learning_item:,
        product:,
        payment_transaction:,
        organization_credit:
       )
    end

    def register_customer_to_learning_item_on_three_sixty(product, learning_item)
      LearningManagementSystems::ThreeSixtyLearning::RegisterCustomerToLearningItemService.call(
        customer:,
        learning_item:,
        product:,
        payment_transaction:,
        organization_credit:
      )
    end

    def deactivation_date(product)
      (Date.today + product.user_deactivation_period_in_days.days).strftime('%Y-%m-%d')
    end
  end
end

# no group, user is added to the default_group
# groups, user is added to the groups and not the default group
# session or programs can be associated to groups in Yunoo
# a group can also be associated to a product
# in any case on user creation, user should be created in his group
