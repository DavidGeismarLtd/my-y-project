class SessionHasAvailableSeatsService < ApplicationService
  def initialize(learning_item_global_id:)
    @learning_item_global_id = learning_item_global_id
  end

  def call
    return true unless learning_item.is_a?(Session)

    learning_item.available_seats_on_lms?

    learning_item.update(fully_booked: learning_item.fully_booked_on_lms?)

    !learning_item.reload.fully_booked
  end

  def learning_item
    @learning_item ||= GlobalID::Locator.locate @learning_item_global_id
  end
end
