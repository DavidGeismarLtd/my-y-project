class SessionHasAvailableSeatsService < ApplicationService
  attr_accessor :learning_item_global_id

  def initialize(learning_item_global_id:)
    self.learning_item_global_id = learning_item_global_id
    super()
  end

  def call
    return true unless learning_item.is_a?(Session)

    learning_item.update!(fully_booked: learning_item.fully_booked_on_lms?)

    !learning_item.reload.fully_booked
  end

  def learning_item
    @learning_item ||= GlobalID::Locator.locate learning_item_global_id
  end
end
