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

      if random_image.try(:[], 'assets').try(:[], 'preview_1500').try(:[], 'url')
        random_image['assets']['preview_1500']['url']
      else
        ::Seed::OpenaiImageGenerationService.call(
          prompt: "Generate an image representing #{topic}"
        )
      end
    end
  end
end
