# frozen_string_literal: true

class InlineModalComponent < ViewComponent::Base
  attr_reader :name

  def initialize(name:)
    @name = name
  end
end
