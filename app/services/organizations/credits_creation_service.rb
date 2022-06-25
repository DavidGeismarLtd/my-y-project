module Organizations
  class CreditsCreationService < ApplicationService
    # products_learning_items [{product_id:, learning_item_global_id, quantity:}]
    def initialize(
      organization_owner_id:,
      products_learning_items:,
      locale:,
      payment_transaction_id:
    )
      @organization_owner_id = organization_owner_id
      @products_learning_items = products_learning_items
      @locale = locale
      @payment_transaction_id = payment_transaction_id
    end

    def call
      @products_learning_items.each do |product_learning_item|
        credits = product_learning_item[:quantity].to_i.times.map do |_t|
          organization_credit_params(product_learning_item[:product_id])
        end
        OrganizationCredit.insert_all(credits)
      end
    end

    private

    def organization_credit_params(product_id)
      {
        account_id: organization_owner.account.id,
        user_id: organization_owner.id,
        product_id: product_id,
        payment_transaction_id: @payment_transaction_id,
        organization_id: organization_owner.organization.id,
        created_at: Time.now,
        updated_at: Time.now
      }
    end

    def organization_owner
      @organization_owner ||= User.find(@organization_owner_id)
    end
  end
end
