# frozen_string_literal: true

class RankingStarsComponent < ViewComponent::Base
  def initialize(percentage:, stars_count: 5)
    @percentage = percentage
    @stars_count = stars_count
  end
end
