# frozen_string_literal: true

# A card representing a product
class SwiperComponent < ViewComponent::Base
  renders_many :slides
  attr_accessor :swiper_responsive_slides_per_view

  def initialize(swiper_responsive_slides_per_view: '1/2/2/2/2')
    self.swiper_responsive_slides_per_view = swiper_responsive_slides_per_view
  end

  def render?
    slides.present?
  end
end
