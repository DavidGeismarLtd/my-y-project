# frozen_string_literal: true

class ProductCtaComponent < ViewComponent::Base
  attr_accessor(
    :product,
    :learning_item,
    :current_cart_has_product,
    :extra_html_klasses,
    :html_id,
    :user,
    :account
  )

  def initialize(
    product:,
    learning_item:,
    current_cart_has_product:,
    extra_html_klasses: nil,
    html_id: nil,
    user: nil
  )
    self.learning_item = learning_item
    self.current_cart_has_product = current_cart_has_product
    self.extra_html_klasses = extra_html_klasses
    self.html_id = html_id
    self.user = user
    self.product = product
    self.account = product.account
    super()
  end

  def render?
    return false if user&.organization_manager?

    return false if current_cart_has_product && product.should_display_sessions_selector?

    true
  end

  def cta_text
    if product.should_display_sessions_selector? && (nil_user_or_customer? || user.admin?)
      return I18n.t('views.programs.show.session_selectable_cta')
    end

    return I18n.t('views.products.show.free_subscribe_cta') if (nil_user_or_customer? || user.admin?) && free_product?

    if (nil_user_or_customer? || user.admin?) && subscription_product?
      return I18n.t('views.products.show.subscribe_cta')
    end

    I18n.t('views.products.show.buy_now_cta')
  end

  def html_klasses
    "#{default_html_klasses} #{extra_html_klasses}"
  end

  def cta_link
    if product.should_display_sessions_selector?
      return sessions_modal_path(locale: I18n.locale, program_id: learning_item.id,
                                 product_id: product.id)
    end

    direct_checkouts_path(checkout: checkout_params)
  end

  def data_attributes
    return helpers.data_remote_modal if product.should_display_sessions_selector?

    {}
  end

  def default_html_klasses
    if product.should_display_sessions_selector? && (nil_user_or_customer? || user.admin?)
      return 'select-session-open btn btn-primary w-full'
    end

    'mb-4 btn btn-primary w-full '
  end

  private

  def checkout_params
    {
      product_id: product.id,
      learning_item_global_id: product.learning_item_global_id
    }
  end

  def subscription_product?
    product.stripe_checkout_mode_subscription?
  end

  def nil_user_or_customer?
    user.nil? || user.customer?
  end

  def free_product?
    product.stripe_checkout_mode_free?
  end
end
