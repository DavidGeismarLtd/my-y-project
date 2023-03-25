# frozen_string_literal: true

require 'open-uri'
module Lms
  module RiseUp
    # import/sync methods for learning_paths
    module ImageProcessingSupport
      extend ActiveSupport::Concern

      # def default_image_config
      #   dimensions = default_image_dimensions
      #   return {} unless dimensions
      #
      #   {
      #     url: default_image_url,
      #     width: dimensions[0],
      #     height: dimensions[1]
      #   }
      # end
      #
      # def default_image_url
      #   "#{self.class::BASE_LMS_IMG_URL}/#{lms_data['_id']}?company=#{account.three_sixty_learning_company_id}"
      # end
      #
      # def default_image_dimensions
      #   FastImage.size(default_image_url)
      # end
    end
  end
end
