# app/decorators/program_decorator.rb
class ProductDecorator < Draper::Decorator
  delegate_all

  def image_cover_url_with_fallbacks(options = {})
    if image_cover.attached?
      h.cl_image_path(image_cover.key, options)
    elsif program && default_lms_image_valid?
      resize_img_params = scale_default_lms_image(options)
      base_url = program.default_lms_image['url'].to_s
      base_url += "&w=#{resize_img_params[:width]}" if resize_img_params[:width]
      base_url += "&h=#{resize_img_params[:height]}" if resize_img_params[:height]
      base_url
    else
      Product::DEFAULT_IMG_COVER
    end
  end

  def scale_default_lms_image(options)
    return unless program

    return options if options[:height] && options[:width]

    if options[:height]
      factor = options[:height].to_f / program.default_lms_image['height'].to_f
      return {
        height: options[:height],
        width: program.default_lms_image['width'].to_f * factor
      }
    elsif options[:width]
      factor = options[:width].to_f / program.default_lms_image['width'].to_f
      return {
        width: options[:width],
        height: program.default_lms_image['height'].to_f * factor
      }
    end
    {}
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
    "#{humanized_money_with_symbol(display_price)} / #{I18n.t("views.price_recurring_interval.short.#{price_recurring_interval}")}"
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
end
