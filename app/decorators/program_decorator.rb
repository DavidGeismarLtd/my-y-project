# app/decorators/program_decorator.rb
class ProgramDecorator < Draper::Decorator
  delegate_all

  def image_cover_url_with_fallbacks(options = {})
    if image_cover.attached?
      h.cl_image_path(image_cover.key, options)
    elsif default_lms_image_valid?
      resize_img_params = scale_default_lms_image(options)
      base_url = default_lms_image['url'].to_s
      base_url += "&w=#{resize_img_params[:width]}" if resize_img_params[:width]
      base_url += "&h=#{resize_img_params[:height]}" if resize_img_params[:height]
      base_url
    else
      Program::DEFAULT_IMG_COVER
    end
  end

  def scale_default_lms_image(options)
    return options if options[:height] && options[:width]

    if options[:height]
      factor = options[:height].to_f / default_lms_image['height'].to_f
      return {
        height: options[:height],
        width: default_lms_image['width'].to_f * factor
      }
    elsif options[:width]
      factor = options[:width].to_f / default_lms_image['width'].to_f
      return {
        width: options[:width],
        height: default_lms_image['height'].to_f * factor
      }
    end
    {}
  end

  def default_lms_image_valid?
    default_lms_image.present? &&
      default_lms_image['width'].present? &&
      default_lms_image['height'].present?
  end

  def program_next_session_tag
    return if session_subscription_mode_unique? && upcoming_date.nil?
    return unless open_for_registrations_session && upcoming_date.nil?

    h.content_tag :div, class: 'tag accent-tag next-session' do
      "#{I18n.t(
        'views.programs.next_session_tag'
      )} #{h.session_formatted_date(
        open_for_registrations_session.startDate
      )}"
    end
  end

  def program_price_format
    return 'NA' unless show_price?

    if session_subscription_mode_selectable?
      return humanized_money_with_symbol(starting_price) if starting_price == max_price

      return "#{humanized_money_with_symbol(starting_price)} - #{humanized_money_with_symbol(max_price)}"
    end

    humanized_money_with_symbol price
  end

  def program_cta(klasses, html_id, current_cart_has_product)
    return program_upcoming_cta if upcoming?

    return program_session_selectable_cta(current_cart_has_product, klasses) if selectable?

    program_buy_cta(klasses, html_id)
  end

  def program_upcoming_cta
    if upcoming_date
      h.content_tag :div, class: 'upcoming-tag accent-tag' do
        "#{I18n.t('views.programs.date.starting_from')} #{l(upcoming_date, format: '%d. %b %Y')}"
      end
    else
      h.content_tag :div, class: 'w-full max-w-hello text-center justify-center upcoming-tag uppercase accent-tag' do
        I18n.t('views.programs.upcoming_tag')
      end
    end
  end

  def cart_cta(cart_session)
    return if upcoming? || selectable?

    if cart_session&.pluck('product_id')&.include?(active_product.id.to_s)
      h.content_tag :div, class: 'text-center' do
        h.link_to(
          I18n.t('ctas.cart.access'),
          h.cart_path,
          class: 'btn btn-tertiary remove-from-cart'
        )
      end
    else
      h.content_tag :div, class: 'text-center' do
        h.link_to(
          I18n.t('ctas.cart.add'),
          h.add_to_cart_path(
            checkout: {
              product_id: active_product.id,
              session_id: open_for_registrations_session.id
            }
          ),
          class: 'btn btn-secondary add-to-cart',
          datalayer_event: 'click',
          datalayer_params: {
            event: 'add_to_cart',
            item_id: id,
            item_name: yunoo_title,
            currency: account.shop.currency,
            price: active_product.price_cents,
            quantity: 1,
            user_id: h.current_user&.id
          }.to_json
        )
      end
    end
  end

  def program_buy_cta(klasses, html_id)
    h.content_tag :div do
      h.link_to(
        I18n.t('views.programs.show.buy_now_cta'),
        h.direct_checkouts_path(
          checkout: {
            product_id: active_product.id,
            session_id: open_for_registrations_session.id
          }
        ),
        datalayer_event: 'click',
        event: 'begin_checkout',
        datalayer_params: {
          items: [
            {
              currency: account.shop.currency,
              item_name: yunoo_title,
              price: active_product.price_cents
            }
          ]
        }.to_json,
        id: html_id,
        class: "buy-cta btn btn-primary w-full #{klasses}"
      )
    end
  end

  def program_session_selectable_cta(current_cart_has_product, klasses = nil)
    # checking if one of the session was added to the cart already
    if current_cart_has_product
      h.link_to(
        I18n.t('ctas.cart.access'),
        h.cart_path,
        class: 'btn btn-tertiary mb-2'
      )
    else
      h.content_tag(
        :button,
        class: "open-modal select-session-open btn btn-primary w-full #{klasses}",
        data: { target_id: 'select-session-modal' }
      ) do
        I18n.t('views.programs.show.session_selectable_cta')
      end
    end
  end

  def program_starting_date_tag
    unless session_subscription_mode_unique?
      h.content_tag :div, class: 'tag mx-1 accent-tag' do
        if open_for_registrations_session
          Date.parse(open_for_registrations_session.startDate).strftime('%d/%m/%Y')
        elsif upcoming_date
          upcoming_date.strftime('%d/%m/%Y')
        else
          I18n.t('views.programs.upcoming_tag')
        end
      end
    end
  end

  def show_price?
    case session_subscription_mode.to_sym
    when :unique
      products.last.present?
    when :selectable
      (products.last.present? && open_for_registrations_session.present?) ||
        has_future_sessions_with_product?
    end
  end
end
