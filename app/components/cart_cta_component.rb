# frozen_string_literal: true

class CartCtaComponent < ViewComponent::Base
  attr_accessor(
    :product,
    :learning_item,
    :current_cart_has_product,
    :extra_html_klasses,
    :html_id
  )

  def initialize(
    product:,
    learning_item:,
    current_cart_has_product:,
    extra_html_klasses: nil,
    html_id: nil
  )
    self.learning_item = learning_item
    self.current_cart_has_product = current_cart_has_product
    self.extra_html_klasses = extra_html_klasses
    self.html_id = html_id
    self.product = product
    super()
  end

  def cta_text
    return I18n.t('ctas.cart.access') if current_cart_has_product

    I18n.t('ctas.cart.add')
    # \cart_session&.pluck('product_id')&.include?(id.to_s)
  end

  def cta_link
    return cart_path if current_cart_has_product

    add_to_cart_path(checkout: checkout_params)
  end

  def should_render?
    if upcoming_learning_item? || subscription_product? || free_product? || (product.should_display_sessions_selector? && !current_cart_has_product)
      return false
    end

    true
  end

  def html_klasses
    "#{default_html_klasses} #{extra_html_klasses}"
  end

  def default_html_klasses
    return 'btn btn-tertiary mb-2' if current_cart_has_product

    'btn btn-secondary add-to-cart'
  end

  private

  def free_product?
    product.stripe_checkout_mode_free?
  end

  def upcoming_learning_item?
    (learning_item.is_a?(Program) && product.available_sessions.blank?) ||
      (learning_item.is_a?(Path) && product.available_path_sessions.blank?)
  end

  def selectable_learning_item?
    (learning_item.is_a?(Program) || learning_item.is_a?(Path)) && learning_item.selectable?
  end

  def subscription_product?
    product.stripe_checkout_mode_subscription?
  end

  def checkout_params
    {
      product_id: product.id,
      learning_item_global_id: product.learning_item_global_id
    }
  end
end
