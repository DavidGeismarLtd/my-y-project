# frozen_string_literal: true

# A card representing a product
class ProgramContentComponent < ViewComponent::Base
  attr_accessor(
    :title,
    :program
  )

  def initialize(title:, program:)
    self.program = program
    self.title = title
    super()
  end

  def ordered_courses
    @ordered_courses ||= program.courses_programs.visible.includes([:string_translations])&.order(:position)
  end

  def human_readable_program_duration
    h.program_duration_presenter(program)
  end

  def render?
    program.visible_courses.present?
  end
end
