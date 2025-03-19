module ProductImageSupport
  extend ActiveSupport::Concern

  def has_image_from_lms?
    learning_item&.has_image_from_lms?
  end

  def image_from_lms(options = {})
    learning_item&.image_from_lms(options)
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

  def banner_url_with_fallback(options = {})
    if banner.attached?
      return ActionController::Base.helpers.cl_image_path(banner.key, options.merge!(secure: true))
    elsif learning_item.respond_to?(:banner)
      return learning_item.banner
    elsif learning_item.respond_to?(:img)
      return learning_item.img
    end

    Product::DEFAULT_IMG_BANNER
  end
end
