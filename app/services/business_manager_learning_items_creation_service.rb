class BusinessManagerLearningItemsCreationService < ApplicationService
  def initialize(
    business_manager_id:,
    products_learning_items:,
    locale:,
    payment_transaction_id:
  )
    @business_manager = BusinessManager.find(business_manager_id)
    @products_learning_items = products_learning_items
    @locale = locale
    @payment_transaction_id = payment_transaction_id
  end

  def call
    @products_learning_items.each do |product_learning_item|
      learning_item = GlobalID::Locator.locate(product_learning_item[:learning_item_global_id])
      credits = product_learning_item[:quantity].to_i.times.map do |_t|
        {
          learning_item_type: learning_item.class.to_s,
          learning_item_id: learning_item.id,
          user_id: @business_manager.id,
          product_id: product_learning_item[:product_id],
          payment_transaction_id: @payment_transaction_id,
          created_at: Time.now,
          updated_at: Time.now
        }
      end
      BusinessManagersLearningItemCredit.insert_all(credits)
    end
  end
end
