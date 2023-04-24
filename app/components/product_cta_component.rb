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

  def should_render?
    return true if user&.organization_owner?

    return false if current_cart_has_product && product.should_display_sessions_selector?

    true
  end

  def cta_text
    return I18n.t('views.programs.upcoming_tag') if upcoming_learning_item?

    return I18n.t('views.products.show.train_collaborators') if organization_manager? && free_product?

    return I18n.t('views.products.show.buy_for_collaborators') if organization_manager? && organization_buy_mode?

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
    return '#' if upcoming_learning_item? || product.should_display_sessions_selector?

    return organization_path(user.organization) if organization_manager? && free_product?

    return '#' if organization_manager? && organization_buy_mode?

    direct_checkouts_path(checkout: checkout_params)
  end

  def data_attributes
    return { target_id: 'select-quantity-modal' } if organization_manager? && organization_buy_mode?

    if product.should_display_sessions_selector? && (nil_user_or_customer? || user.admin?)
      return {
        controller: 'remote-modal',
        action: 'click->remote-modal#display',
        remote_modal_url_value: sessions_modal_path(locale: I18n.locale),
        remote_modal_params_value: {
          program_id: learning_item.id,
          product_id: product.id
        }
      }
    end

    {}
  end

  def default_html_klasses
    return 'w-full max-w-hello text-center justify-center upcoming-tag uppercase accent-tag' if upcoming_learning_item?

    return 'btn btn-secondary w-full' if organization_manager? && free_product?

    return 'open-modal btn btn-secondary w-full' if organization_manager? && organization_buy_mode?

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

  def no_upcoming_session?
    product&.program? && product.learning_item_global_id.nil?
  end

  def subscription_product?
    product.stripe_checkout_mode_subscription?
  end

  def nil_user_or_customer?
    user.nil? || user.customer?
  end

  def organization_buy_mode?
    user.organization.management_mode_buy?
  end

  def organization_manager?
    user&.organization_manager?
  end

  def free_product?
    product.stripe_checkout_mode_free?
  end

  def upcoming_learning_item?
    return false if learning_item.nil?

    case account.lms_type
    when 'three_sixty_learning'
      learning_item.sessionable? && product.available_sessions.empty?
    else
      false
    end
  end
end
