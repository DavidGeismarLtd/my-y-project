# frozen_string_literal: true

module IndividualLearners
  # products_learning_items = { product_id:, learning_item_id:}
  class CreateAndRegisterCustomerToLearningItemsService < ApplicationService
    attr_accessor(
      :customer,
      :products_learning_items,
      :locale,
      :payment_transaction
    )

    def initialize(
      customer:,
      products_learning_items:,
      payment_transaction: nil,
      locale: 'fr'
    )
      self.customer = customer
      self.products_learning_items = products_learning_items
      self.locale = locale
      self.payment_transaction = payment_transaction
      super()
    end

    def call
      LmsUserCreationService.call(
        user: customer,
        groups: groups,
        locale: locale
      )
      RegisterCustomerToLearningItemsService.call(
        customer: customer,
        products_learning_items: products_learning_items,
        payment_transaction: payment_transaction
      )
    end

    private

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
