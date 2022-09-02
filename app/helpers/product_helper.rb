module ProductHelper
  SMALL_CARD_TITLE_CHAR_LIMIT = 69
  def product_short_yunoo_title(product)
    product.yunoo_title[0..SMALL_CARD_TITLE_CHAR_LIMIT] if product.yunoo_title
  end

  def should_display_excluding_tax_label?(product)
    return false if product.stripe_checkout_mode_free?

    product.display_price_kind == 'price_without_tax' || current_user&.organization_manager?
  end

  def product_short_yunoo_description(product)
    return product.short_description if product.short_description

    product.headline
  end
end
