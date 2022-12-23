# frozen_string_literal: true

# A title description component
class TitleDescriptionComponent < ViewComponent::Base
  attr_accessor(
    :title,
    :description
  )

  def initialize(title:, description:)
    self.title = title
    self.description = description
    super()
  end

  def render?
    description.present? && title.present?
  end
end
