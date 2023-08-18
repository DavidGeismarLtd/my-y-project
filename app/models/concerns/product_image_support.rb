module ProductImageSupport
  extend ActiveSupport::Concern

  included do
    delegate :has_image_from_lms?, :image_from_lms, to: :learning_item
  end

  def image_cover_url_with_fallbacks(options = {})
    if image_cover.attached?
      return ActionController::Base.helpers.cl_image_path(image_cover.key,
                                                          options.merge!(secure: true))
    end

    if has_image_from_lms?
      lms_image = image_from_lms(options)

      return lms_image if lms_image.present?
    end

    Product::DEFAULT_IMG_COVER
  end
end
