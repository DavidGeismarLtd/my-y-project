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

    return image_from_lms(options) if has_image_from_lms?

    Product::DEFAULT_IMG_COVER
  end
end
