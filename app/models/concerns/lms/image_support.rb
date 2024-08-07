module Lms
  module ImageSupport
    extend ActiveSupport::Concern
    included do
      has_one_attached :image_cover, dependent: :detach
    end

    HAS_IMAGE_FROM_LMS_CLASSES = %w[
      RiseUp::Training
      ThreeSixtyLearning::Program
      ThreeSixtyLearning::Path
    ]

    def image_from_lms(options = {})
      return nil unless has_image_from_lms?

      case account&.lms_type
      when 'three_sixty_learning'
        return scaled_image_url(options) if default_lms_image_valid?
      when 'rise_up'
        return banner if banner
        return img if img
      end
    end

    def has_image_from_lms?
      HAS_IMAGE_FROM_LMS_CLASSES.include?(self.class.to_s)
    end

    def default_lms_image
      {}
    end

    def image_cover_url_with_fallbacks(options = {})
      if image_cover.attached?
        return ActionController::Base.helpers.cl_image_path(image_cover.key,
                                                            options.merge!(secure: true))
      end

      Product::DEFAULT_IMG_COVER
    end
  end
end
