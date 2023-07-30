module Organizations
  class CreditsCreationService < ApplicationService
    attr_accessor(
      :organization_owner,
      :products_learning_items,
      :locale,
      :payment_transaction,
      :subscription
    )

    # products_learning_items [{product_id:, learning_item_global_id, quantity:}]
    def initialize(
      organization_owner:,
      products_learning_items:,
      locale:,
      payment_transaction:,
      subscription: nil
    )
      self.organization_owner = organization_owner
      self.products_learning_items = products_learning_items
      self.locale = locale
      self.payment_transaction = payment_transaction
      self.subscription = subscription
      super()
    end

    def call
      products_learning_items.each do |product_learning_item|
        quantity = product_learning_item[:quantity].blank? ? 1 : product_learning_item[:quantity]
        create_organization_credits(
          product_learning_item[:product_id],
          quantity
        )
      end
    end

    private

    def create_organization_credits(product_id, quantity = 1)
      OrganizationCredit.insert_all(
        credits_params(
          product_id,
          quantity
        )
      )
    end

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
        payment_transaction_id: payment_transaction.id,
        organization_id: organization_owner.organization.id,
        created_at: Time.now,
        updated_at: Time.now,
        subscription_id: subscription&.id,
        kind: 'product'
      }
    end
  end
end
