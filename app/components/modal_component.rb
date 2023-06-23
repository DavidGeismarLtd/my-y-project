# frozen_string_literal: true

class ModalComponent < ViewComponent::Base
  attr_reader :title

  renders_one :button

  def initialize(title:)
    @title = title
  end
end
