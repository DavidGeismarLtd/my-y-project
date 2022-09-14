# frozen_string_literal: true

class RankingStarsComponent < ViewComponent::Base
  def initialize(percentage:, stars_count: 5)
    @percentage = percentage
    @stars_count = stars_count
    super()
  end

  def valid_percentage
    return false if @percentage.nil?

    @percentage >= 0 && @percentage <= 100
  end
end
