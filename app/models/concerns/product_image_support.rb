module ProductImageSupport
  extend ActiveSupport::Concern

  def image_cover_url_with_fallbacks(options = {})
    if image_cover.attached?
      return ActionController::Base.helpers.cl_image_path(image_cover.key,
                                                          options.merge!(secure: true))
    end

    case learning_item.class.to_s.underscore.split('/').first
    when 'three_sixty_learning'
      if (three_sixty_learning_program || three_sixty_learning_path) && default_lms_image_valid?
        return scaled_image_url(options)
      end
    when 'rise_up'
      if learning_item.is_a?(RiseUp::Training)
        return learning_item.banner if learning_item.banner
        return learning_item.img if learning_item.img
      end
    end

    Product::DEFAULT_IMG_COVER
  end

  private

  def default_lms_image_valid?
    learning_item.default_lms_image.present? &&
      learning_item.default_lms_image['width'].present? &&
      learning_item.default_lms_image['height'].present?
  end

  def scaled_image_url(options)
    resize_img_params = scale_default_lms_image(options)
    base_url = learning_item.default_lms_image['url'].to_s
    base_url += "&w=#{resize_img_params[:width]}" if resize_img_params[:width]
    base_url += "&h=#{resize_img_params[:height]}" if resize_img_params[:height]
    base_url
  end

  def scale_default_lms_image(options)
    return options if options[:height] && options[:width]

    return scaled_width_options(options) if options[:height]

    return scaled_height_options(options) if options[:width]

    {}
  end

  def scaled_height_options(options)
    factor = options[:width].to_f / learning_item.default_lms_image['width']
    {
      width: options[:width],
      height: learning_item.default_lms_image['height'].to_f * factor
    }
  end

  def scaled_width_options(options)
    factor = options[:height].to_f / learning_item.default_lms_image['height']
    {
      height: options[:height],
      width: learning_item.default_lms_image['width'].to_f * factor
    }
  end
end
