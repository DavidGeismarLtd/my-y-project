# frozen_string_literal: true

class ReadMoreLessTextComponent < ViewComponent::Base
  attr_accessor :text

  def initialize(text:)
    self.text = text
    super()
  end
end
