class OrganizationCreditsCreationService < ApplicationService
  def initialize(
    organization_manager_id:,
    products_learning_items:,
    locale:,
    payment_transaction_id:
  )
    @organization_manager = User.find(organization_manager_id)
    @products_learning_items = products_learning_items
    @locale = locale
    @payment_transaction_id = payment_transaction_id
  end

  def call
    @products_learning_items.each do |product_learning_item|
      learning_item = GlobalID::Locator.locate(product_learning_item[:learning_item_global_id])
      credits = product_learning_item[:quantity].to_i.times.map do |_t|
        {
          account_id: @organization_manager.account.id,
          learning_item_type: learning_item.class.to_s,
          learning_item_id: learning_item.id,
          user_id: @organization_manager.id,
          product_id: product_learning_item[:product_id],
          payment_transaction_id: @payment_transaction_id,
          organization_id: @organization_manager.organization.id,
          created_at: Time.now,
          updated_at: Time.now
        }
      end
      OrganizationCredit.insert_all(credits)
    end
  end
end
