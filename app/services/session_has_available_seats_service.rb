class SessionHasAvailableSeatsService < ApplicationService
  attr_accessor :learning_item

  def initialize(learning_item_global_id:)
    self.learning_item = GlobalID::Locator.locate learning_item_global_id
    super()
  end

  def call
    return true unless learning_item.is_a?(ThreeSixtyLearning::Session)

    learning_item.update!(
      fully_booked: learning_item.fully_booked_on_lms?
    )
    !learning_item.reload.fully_booked
  end
end
