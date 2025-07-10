module Seed
  class ShutterstockImageService < ApplicationService
    attr_accessor :topic

    def initialize(topic:, aspect_ratio: '1.7778')
      self.topic = topic
    end

    def call
      result = search_and_select_image(topic)

      unless result
        self.topic = 'education'
        result = search_and_select_image(topic)
      end

      result
    rescue RestClient::TooManyRequests => e
    end

    private

    def search_and_select_image(search_topic)
      result = ShutterstockRuby::Images.search(search_topic)

      # Select a random element from the data array
      random_image = result['data'].sample

      return unless random_image.try(:[], 'assets').try(:[], 'preview_1500').try(:[], 'url')

      random_image['assets']['preview_1500']['url']
    end
  end
end
