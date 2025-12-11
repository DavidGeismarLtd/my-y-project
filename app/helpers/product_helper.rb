module ProductHelper
  include ActionView::Helpers::DateHelper

  def format_price(product, price_cents, currency_code = nil)
    return I18n.t('views.products.show.price_free') if product.acquisition_mode_free?

    currency_code ||= current_currency.code
    return humanized_price(price_cents, currency_code) unless product.subscription_pricing?

    return price_format_for_subscription(product, humanized_price(price_cents, currency_code)) if product.subscription_pricing?
  end

  def currency_symbol(currency)
    Money::Currency.new(currency.code).symbol
  end

  def humanized_price(price_cents, currency_code = nil)
    currency_code ||= current_currency.code
    Money.from_cents(price_cents, currency_code).format
  end

  def price_format_for_subscription(product, humanized_price)
    "#{humanized_price} / #{formatted_billing_interval(product)}"
  end

  def formatted_billing_interval(product)
    I18n.t("views.price_recurring_interval.short.#{product.price_recurring_interval}")
  end

  def buy_cta_text(product)
    if product.acquisition_mode_free? || product.allow_registration_request
      return I18n.t('views.products.show.free_subscribe_cta')
    end
    return I18n.t('views.products.show.subscribe_cta') if product.acquisition_mode_subscription?

    I18n.t('views.products.show.buy_now_cta')
  end

  def should_show_add_to_cart(product)
    product.acquisition_mode_payment? && product.allow_online_payment
  end

  def present_duration(product)
    distance_of_time_in_words(product.duration_in_minutes.minutes)
  end

  def available_products_for_invoicing
    Product.available_for_invoicing(current_tenant.invoicing_service).map do |product|
      { id: product.id, yunoo_title: product.yunoo_title }
    end
  end

  def product_component_description_line_clamp_class(product)
    if product.skills.present? && product.languages.present?
      'line-clamp-3'
    elsif product.skills.present? || product.languages.present?
      'line-clamp-4'
    else
      'line-clamp-5'
    end
  end
end
