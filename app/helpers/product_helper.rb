module ProductHelper
  include ActionView::Helpers::DateHelper
  def format_price(product, price_cents)
    return I18n.t('views.products.show.price_free') if product.stripe_checkout_mode_free?

    humanized_price = Money.from_cents(price_cents, current_currency.code).format

    return price_format_for_subscription(product, humanized_price) if product.stripe_checkout_mode_subscription?

    humanized_price
  end

  def product_cta_text(product)
    if product.should_display_sessions_selector?
      I18n.t('views.programs.show.session_selectable_cta')
    elsif product.stripe_checkout_mode_free?
      I18n.t('views.products.show.free_subscribe_cta')
    elsif product.stripe_checkout_mode_subscription?
      I18n.t('views.products.show.subscribe_cta')
    else
      I18n.t('views.products.show.buy_now_cta')
    end
  end

  def product_cta_link(product)
    return unless product.should_display_sessions_selector?

    sessions_modal_path(locale: I18n.locale, sessionable_id: product.learning_item.to_global_id,
                        product_id: product.id)
  end

  def price_format_for_subscription(product, humanized_price)
    %(
      #{humanized_price} /
      #{I18n.t("views.price_recurring_interval.short.#{product.price_recurring_interval}")}
    )
  end

  def buy_cta_text(product)
    return I18n.t('views.products.show.free_subscribe_cta') if product.stripe_checkout_mode_free?
    return I18n.t('views.products.show.subscribe_cta') if product.stripe_checkout_mode_subscription?

    I18n.t('views.products.show.buy_now_cta')
  end

  def present_duration(product)
    distance_of_time_in_words(product.duration_in_minutes.minutes)
  end
end
