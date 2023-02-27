# frozen_string_literal: true

module IndividualLearners
  class RegisterLearnerToLearningItemsService < ApplicationService
    attr_accessor :products_learning_items, :learner, :payment_transaction, :organization_credit, :account

    # products {learning_item_global_id, product_id}
    def initialize(products_learning_items:, learner:, payment_transaction: nil, organization_credit: nil)
      self.learner = learner
      self.account = learner.account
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
      end
    end

    private

    def register_user_to_learning_item!(product, learning_item)
      case account.lms_type
      when 'moodle'
        register_learner_to_course_on_moodle(product, learning_item)
      when 'three_sixty_learning'
        register_learner_to_learning_item_on_three_sixty(product, learning_item)
      end
    end

    def register_learner_to_course_on_moodle(product, learning_item)
      LearningManagementSystems::Moodle::RegisterLearnerToLearningItemService.call(
        learner:,
        learning_item:,
        product:,
        payment_transaction:,
        organization_credit:
      )
    end

    def register_learner_to_learning_item_on_three_sixty(product, learning_item)
      LearningManagementSystems::ThreeSixtyLearning::RegisterLearnerToLearningItemService.call(
        learner:,
        learning_item:,
        product:,
        payment_transaction:,
        organization_credit:
      )
    end
  end
end

# no group, user is added to the default_group
# groups, user is added to the groups and not the default group
# session or programs can be associated to groups in Yunoo
# a group can also be associated to a product
# in any case on user creation, user should be created in his group
