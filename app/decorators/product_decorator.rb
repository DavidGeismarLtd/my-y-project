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

  def cta(klasses, html_id, current_cart_has_product)
    return program_upcoming_cta if program&.upcoming?

    if h.current_user&.organization_manager? && stripe_checkout_mode_free?
      return go_to_organization_dashboard_cta(klasses)
    end

    if h.current_user&.organization_manager? && h.current_user.organization.management_mode_buy?
      return organization_cta(klasses,
                              html_id)
    end

    if program&.selectable? && nil_current_user_or_customer?
      return program_session_selectable_cta(current_cart_has_product,
                                            klasses)
    end

    buy_cta(klasses, html_id) if nil_current_user_or_customer?
  end

  def nil_current_user_or_customer?
    h.current_user.nil? || h.current_user.customer?
  end

  def program_upcoming_cta
    h.content_tag :div, class: 'w-full max-w-hello text-center justify-center upcoming-tag uppercase accent-tag' do
      I18n.t('views.programs.upcoming_tag')
    end
  end

  def cart_cta(cart_session)
    return if program&.upcoming? || program&.selectable? || stripe_checkout_mode_subscription?

    return go_to_cart_cta if cart_session&.pluck('product_id')&.include?(id.to_s)

    add_to_cart_cta if stripe_checkout_mode_payment?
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

  def go_to_organization_dashboard_cta(klasses)
    h.content_tag :div, class: 'text-center' do
      h.link_to(
        I18n.t('views.products.show.train_collaborators'),
        h.organization_path(h.current_user.organization),
        class: "btn btn-secondary w-full #{klasses}"
      )
    end
  end

  def organization_cta(klasses, html_id)
    h.content_tag :div, class: 'text-center' do
      h.link_to(
        I18n.t('views.products.show.buy_for_collaborators'),
        '#',
        class: "open-modal btn btn-secondary w-full #{klasses}",
        data: { target_id: 'select-quantity-modal' },
        id: html_id
      )
    end
  end

  def buy_cta_text
    return I18n.t('views.products.show.free_subscribe_cta') if stripe_checkout_mode_free?
    return I18n.t('views.products.show.subscribe_cta') if stripe_checkout_mode_subscription?

    I18n.t('views.products.show.buy_now_cta')
  end

  def buy_cta(klasses, html_id)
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
    {
      product_id: id,
      learning_item_global_id: learning_item_global_id
    }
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
      class: "select-session-open btn btn-primary w-full #{klasses}",
      data: {
        modal_param_program_id: program.id,
        modal_remote_url: h.sessions_modal_path,
        modal_param_product_id: id
      }
    ) do
      I18n.t('views.programs.show.session_selectable_cta')
    end
  end
end
