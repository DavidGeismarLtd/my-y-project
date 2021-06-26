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
    return 'NA' if active_product.nil? && session_subscription_mode_auto?

    if session_subscription_mode_selectable?
      return "#{I18n.t('views.programs.price.starting_from')} #{humanized_money_with_symbol(starting_price)}"
    end

    humanized_money_with_symbol price
  end

  def program_cta(klasses, html_id, cart_session)
    return program_upcoming_cta if upcoming?

    return program_session_selectable_cta(cart_session, klasses) if selectable?

    program_buy_cta(klasses, html_id, cart_session)
  end

  def program_upcoming_cta
    if upcoming_date
      h.content_tag :div, class: 'upcoming-tag accent-tag' do
        "#{I18n.t('views.programs.date.starting_from')} #{l(upcoming_date, format: '%d. %b %Y')}"
      end
    else
      h.content_tag :div, class: 'upcoming-tag uppercase accent-tag' do
        I18n.t('views.programs.upcoming_tag')
      end
    end
  end

  def cart_cta(cart_session)
    h.content_tag :div, class: 'mb-2' do
      if cart_session&.pluck('product_id')&.include?(active_product.id.to_s)
        h.content_tag :div, class: 'text-center' do
          h.link_to(
            'Remove from cart ',
            h.remove_from_cart_path(
              product_id: active_product.id
            ),
            class: 'text-color-gradient-bg text-lg text-semibold hover:underline'
          ) +
            h.content_tag(:i, '', class: 'fas fa-cart-plus text-xl text-color-gradient-bg')
        end
      else
        h.content_tag :div, class: 'text-center' do
          h.link_to(
            'Ajouter au panier',
            h.add_to_cart_path(
              checkout: {
                product_id: active_product.id,
                session_id: open_for_registrations_session.id
              }
            ),
            class: 'text-color-gradient-bg text-lg text-center text-semibold hover:underline'
          ) +
            h.content_tag(:i, '', class: 'fas fa-cart-plus text-xl text-color-gradient-bg')
        end
      end
    end
  end

  def program_buy_cta(klasses, html_id, cart_session)
    h.content_tag :div do
      cart_cta(cart_session) +
        h.link_to(
          I18n.t('views.programs.show.buy_now_cta'),
          h.direct_checkouts_path(
            checkout: {
              product_id: active_product.id,
              session_id: open_for_registrations_session.id
            }
          ),
          id: html_id,
          class: "btn btn-tertiary w-full  #{klasses}",
          data: {
            'program-id': id,
            'session-id': open_for_registrations_session.id
          },
          remote: h.ready_to_checkout?,
          method: :post
        )
    end
  end

  def program_session_selectable_cta(cart_session, klasses = nil)
    # checking if one of the session was added to the cart already
    product_id = (cart_session&.pluck('product_id') & sessions.map { |s| s.active_product.id.to_s }).first
    if product_id
      h.link_to(
        'Remove from cart',
        h.remove_from_cart_path(
          product_id: product_id
        ),
        class: 'btn bg-gray-200 mb-2'
      )
    else
      h.content_tag(
        :button,
        class: "open-modal btn btn-primary w-full #{klasses}",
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
end
