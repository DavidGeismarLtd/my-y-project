# frozen_string_literal: true

# A card representing a product
class ProgramContentComponent < ViewComponent::Base
  attr_accessor(
    :title,
    :product,
    :program
  )

  def initialize(title:, product:, program:)
    self.program = program
    self.product = product.decorate
    self.title = title
    super()
  end

  def ordered_courses
    @ordered_courses ||= program.courses_programs.visible.includes([:string_translations])&.order(:position)
  end

  def render?
    program.visible_courses.present?
  end
end
