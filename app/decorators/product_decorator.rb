# app/decorators/program_decorator.rb
class ProductDecorator < Draper::Decorator
  delegate_all

  def image_cover_url_with_fallbacks(options = {})
    if image_cover.attached?
      h.cl_image_path(image_cover.key, options)
    elsif program && default_lms_image_valid?
      resize_img_params = scale_default_lms_image(options)
      base_url = learning_item.default_lms_image['url'].to_s
      base_url += "&w=#{resize_img_params[:width]}" if resize_img_params[:width]
      base_url += "&h=#{resize_img_params[:height]}" if resize_img_params[:height]
      base_url
    else
      Product::DEFAULT_IMG_COVER
    end
  end

  def scale_default_lms_image(options)
    return options if options[:height] && options[:width]

    if options[:height]
      factor = options[:height].to_f / learning_item.default_lms_image['height'].to_f
      return {
        height: options[:height],
        width: learning_item.default_lms_image['width'].to_f * factor
      }
    elsif options[:width]
      factor = options[:width].to_f / learning_item.default_lms_image['width'].to_f
      return {
        width: options[:width],
        height: learning_item.default_lms_image['height'].to_f * factor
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
    return price_format_for_subscription if stripe_checkout_mode_subscription?

    return humanized_money_with_symbol(price) unless program&.session_subscription_mode_selectable?

    session_selectable_price_range
  end

  def price_format_for_subscription
    "#{humanized_money_with_symbol(price)} / #{I18n.t("views.price_recurring_interval.short.#{price_recurring_interval}")}"
  end

  def session_selectable_price_range
    return humanized_money_with_symbol(program.starting_price) if program.starting_price == program.max_price

    "#{humanized_money_with_symbol(program.starting_price)} - #{humanized_money_with_symbol(program.max_price)}"
  end

  def cta(klasses, html_id, current_cart_has_product)
    return program_upcoming_cta if program&.upcoming?

    return program_session_selectable_cta(current_cart_has_product, klasses) if program&.selectable?

    buy_cta(klasses, html_id)
  end

  def program_upcoming_cta
    h.content_tag :div, class: 'w-full max-w-hello text-center justify-center upcoming-tag uppercase accent-tag' do
      I18n.t('views.programs.upcoming_tag')
    end
  end

  def cart_cta(cart_session)
    return if program&.upcoming? || program&.selectable? || stripe_checkout_mode_subscription?

    return go_to_cart_cta if cart_session&.pluck('product_id')&.include?(id.to_s)

    add_to_cart_cta
  end

  def add_to_cart_cta
    h.content_tag :div, class: 'text-center' do
      h.link_to(
        I18n.t('ctas.cart.add'),
        h.add_to_cart_path(
          checkout: checkout_params
        ),
        class: 'btn btn-secondary add-to-cart'
      )
    end
  end

  def buy_cta_text
    return I18n.t('views.products.show.subscribe_cta') if stripe_checkout_mode_subscription?

    I18n.t('views.products.show.buy_now_cta')
  end

  def buy_cta(klasses, html_id)
    cta_text = program.active_product.free ? "s'inscrire" : I18n.t('views.programs.show.buy_now_cta')
    h.content_tag :div do
      h.link_to(
        buy_cta_text,
        h.direct_checkouts_path(
          checkout: checkout_params
        ),
        id: html_id,
        class: "btn btn-primary w-full  #{klasses}"
      )
    end
  end

  def checkout_params
    base_params = { product_id: id }
    return base_params.merge(program_params) if program

    base_params.merge(group_params) if group
  end

  def program_params
    { session_id: program.open_for_registrations_session.id }
  end

  def group_params
    { group_id: group.id }
  end

  def go_to_cart_cta
    h.link_to(
      I18n.t('ctas.cart.access'),
      h.cart_path,
      class: 'btn btn-tertiary mb-2'
    )
  end

  def program_session_selectable_cta(current_cart_has_product, klasses = nil)
    # checking if one of the session was added to the cart already
    return go_to_cart_cta if current_cart_has_product

    h.content_tag(
      :button,
      class: "open-modal select-session-open btn btn-primary w-full #{klasses}",
      data: { target_id: 'select-session-modal' }
    ) do
      I18n.t('views.programs.show.session_selectable_cta')
    end
  end
end
