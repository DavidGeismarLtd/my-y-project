module Organizations
  class UpdateSubscriptionQuantityService < ApplicationService
    attr_accessor(
      :subscription,
      :locale,
      :quantity_update_value,
      :product_id,
      :end_of_billing_period
    )

    # products_learning_items [{product_id:, learning_item_global_id, quantity:}]
    def initialize(subscription:, locale:, quantity_update_value:, product_id:, end_of_billing_period:)
      self.subscription = subscription
      self.locale = locale
      self.quantity_update_value = quantity_update_value
      self.product_id = product_id
      self.end_of_billing_period = end_of_billing_period
      super()
    end

    def call
      return if quantity_update_value.zero?

      if quantity_update_value.positive?
        Organizations::BulkCreditCreationService.call(
          product_id:,
          organization_owner: subscription.user,
          quantity: quantity_update_value,
          payment_transaction: nil,
          subscription:
        )
      else
        Organizations::ExpireOrganizationCreditsService.call(
          organization_id: subscription.user.organization_id,
          product_id:,
          quantity: quantity_update_value.abs,
          end_of_billing_period:
        )
      end
    end
  end
end
