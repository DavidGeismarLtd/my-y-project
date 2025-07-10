# frozen_string_literal: true

# A card representing a moodle_course
class MoodleCourseComponent < ViewComponent::Base
  attr_accessor(
    :moodle_course,
    :currency
  )

  def initialize(moodle_course:)
    self.moodle_course = moodle_course
    super()
  end

  def datalayer_params
    {
      event: 'select_item',
      user_id: helpers.current_user&.id,
      ecommerce: {
        items: items_params
      }
    }
  end

  private

  def items_params
    [{
      item_id: moodle_course.id,
      item_name: moodle_course.yunoo_title,
      quantity: 1
    }]
  end
end
