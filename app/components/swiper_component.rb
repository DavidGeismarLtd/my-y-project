# frozen_string_literal: true

# A card representing a product
class SwiperComponent < ViewComponent::Base
  renders_many :slides

  def render?
    slides.present?
  end
end
