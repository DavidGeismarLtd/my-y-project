class FullSessionValidationService < ApplicationService
  def initialize(learning_item_global_id:)
    @learning_item_global_id = learning_item_global_id
  end

  def call
    return true unless learning_item.is_a?(Session)

    learning_item.available_seats?
  end

  def learning_item
    @learning_item ||= GlobalID::Locator.locate @learning_item_global_id
  end
end
