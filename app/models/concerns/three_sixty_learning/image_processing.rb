module ThreeSixtyLearning
  module ImageProcessing
    extend ActiveSupport::Concern

    def default_lms_image_valid?
      default_lms_image.present? &&
        default_lms_image['width'].present? &&
        default_lms_image['height'].present?
    end

    def scaled_image_url(options)
      resize_img_params = scale_default_lms_image(options)
      base_url = default_lms_image['url'].to_s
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
      factor = options[:width].to_f / default_lms_image['width']
      {
        width: options[:width],
        height: default_lms_image['height'].to_f * factor
      }
    end

    def scaled_width_options(options)
      factor = options[:height].to_f / default_lms_image['height']
      {
        height: options[:height],
        width: default_lms_image['width'].to_f * factor
      }
    end
  end
end
