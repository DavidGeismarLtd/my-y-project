module Seed
  class ShutterstockImageService < ApplicationService
    attr_accessor :topic

    def initialize(topic:, apect_ratio: '1.7778')
      self.topic = topic
    end

    def call
      result = ShutterstockRuby::Images.search(topic)

      # Select a random element from the data array
      random_image = result['data'].sample

      random_image['assets']['preview_1500']['url']
      # {ai_search: true, ai_industry: 'e-learning', ai_objective: 'conversions', aspect_ratio:}
    end
  end
end
