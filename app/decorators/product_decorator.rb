# app/decorators/product_decorator.rb
class ProductDecorator < Draper::Decorator
  delegate_all

  def image_cover_url_with_fallbacks(options = {})
    return h.cl_image_path(image_cover.key, options) if image_cover.attached?

    return scaled_image_url(options) if program && default_lms_image_valid?

    Product::DEFAULT_IMG_COVER
  end

  def default_lms_image_valid?
    program.default_lms_image.present? &&
      program.default_lms_image['width'].present? &&
      program.default_lms_image['height'].present?
  end

  def price_format
    return I18n.t('views.products.show.price_free') if stripe_checkout_mode_free?

    return price_format_for_subscription if stripe_checkout_mode_subscription?

    humanized_money_with_symbol(display_price)
  end

  def price_format_for_subscription
    %(
      #{humanized_money_with_symbol(display_price)} /
      #{I18n.t("views.price_recurring_interval.short.#{price_recurring_interval}")}
    )
  end

  def display_price
    return price_without_tax if display_price_kind == 'price_without_tax' || h.current_user&.organization_manager?

    price
  end

  def buy_cta_text
    return I18n.t('views.products.show.free_subscribe_cta') if stripe_checkout_mode_free?
    return I18n.t('views.products.show.subscribe_cta') if stripe_checkout_mode_subscription?

    I18n.t('views.products.show.buy_now_cta')
  end

  def duration?
    duration_in_hours.positive? || duration_in_minutes.positive?
  end

  def present_duration
    total_duration = "#{present_duration_in_hours} #{present_duration_in_minutes}"

    "- #{total_duration}" if total_duration.present?
  end

  def duration_unit_hours
    return 'hours' if duration_in_hours > 1

    return 'hour' if duration_in_hours == 1
  end

  def duration_unit_minutes
    return 'minutes' if duration_in_minutes > 1

    return 'minute' if duration_in_minutes == 1
  end

  private

  def present_duration_in_minutes
    return unless duration_in_minutes.positive?

    I18n.t('views.products.show.program_duration.minutes', minutes: duration_in_minutes)
  end

  def present_duration_in_hours
    return unless duration_in_minutes.positive?

    I18n.t('views.products.show.program_duration.hours', hours: duration_in_hours)
  end

  def scaled_image_url(options)
    resize_img_params = scale_default_lms_image(options)
    base_url = program.default_lms_image['url'].to_s
    base_url += "&w=#{resize_img_params[:width]}" if resize_img_params[:width]
    base_url += "&h=#{resize_img_params[:height]}" if resize_img_params[:height]
    base_url
  end

  def scale_default_lms_image(options)
    return unless program

    return options if options[:height] && options[:width]

    return scaled_width_options(options) if options[:height]

    return scaled_height_options(options) if options[:width]

    {}
  end

  def scaled_height_options(options)
    factor = options[:width].to_f / program.default_lms_image['width']
    {
      width: options[:width],
      height: program.default_lms_image['height'].to_f * factor
    }
  end

  def scaled_width_options(options)
    factor = options[:height].to_f / program.default_lms_image['height']
    {
      height: options[:height],
      width: program.default_lms_image['width'].to_f * factor
    }
  end
end
