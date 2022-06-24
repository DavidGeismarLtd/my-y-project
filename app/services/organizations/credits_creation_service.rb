module Organizations
  class CreditsCreationService < ApplicationService
    # products_learning_items [{product_id:, learning_item_global_id}]
    def initialize(
      organization_manager_id:,
      products_learning_items:,
      locale:,
      payment_transaction_id:
    )
      @organization_manager_id = organization_manager_id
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
        account_id: organization_manager.account.id,
        user_id: organization_manager.id,
        product_id: product_id,
        payment_transaction_id: @payment_transaction_id,
        organization_id: organization_manager.organization.id,
        created_at: Time.now,
        updated_at: Time.now
      }
    end

    def organization_manager
      @organization_manager ||= User.find(@organization_manager_id)
    end
  end
end
