module Organizations
  class BulkCreditCreationService < ApplicationService
    attr_accessor(
      :organization_owner,
      :product_id,
      :quantity,
      :payment_transaction,
      :subscription
    )

    # products_learning_items [{product_id:, learning_item_global_id, quantity:}]
    def initialize(organization_owner:, product_id:, quantity: 1, payment_transaction: nil, subscription: nil)
      self.organization_owner = organization_owner
      self.product_id = product_id
      self.quantity = quantity
      self.payment_transaction = payment_transaction
      self.subscription = subscription
      super()
    end

    def call
      OrganizationCredit.insert_all(
        credits_params(
          product_id,
          quantity
        )
      )
    end

    private

    def credits_params(product_id, quantity = 1)
      quantity.to_i.times.map do |_t|
        organization_credit_params(product_id)
      end
    end

    def organization_credit_params(product_id)
      {
        account_id: organization_owner.account.id,
        user_id: organization_owner.id,
        product_id:,
        payment_transaction_id: payment_transaction&.id,
        organization_id: organization_owner.organization.id,
        created_at: Time.now,
        updated_at: Time.now,
        subscription_id: subscription&.id,
        kind: 'product'
      }
    end
  end
end
