# frozen_string_literal: true

class ModalComponent < ViewComponent::Base
  attr_reader :title, :subtitle, :wide

  renders_one :button

  def initialize(title:, subtitle: nil, wide: false)
    @title = title
    @subtitle = subtitle
    @wide = wide
  end
end
