# frozen_string_literal: true

class ModalComponent < ViewComponent::Base
  attr_reader :title, :subtitle

  renders_one :button

  def initialize(title:, subtitle: nil)
    @title = title
    @subtitle = subtitle
  end
end
