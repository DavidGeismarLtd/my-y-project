module StripeProductSupport
  include StripeSupport
  extend ActiveSupport::Concern
  included do
    attr_accessor :skip_sync_stripe

    after_save :sync_stripe_product_price, unless: :skip_sync_stripe
    validates :stripe_product_description, length: { minimum: 5, maximum: 250 }, allow_blank: false
    validates :stripe_product_name, length: { minimum: 5, maximum: 250 }, allow_blank: false
  end

  def sync_stripe_product_price
    Stripe.api_key = stripe_platform_secret_key(account)
    create_or_update_stripe_product if should_touch_stripe_product?
    create_stripe_price if should_create_stripe_price?
  end

  def should_touch_stripe_product?
    return false if Rails.env.test?

    return false if learning_item_type == 'Session'

    (stripe_test_product_id.nil? ||
      stripe_live_product_id.nil? ||
      any_stripe_product_attributes_changed?)
  end

  def should_create_stripe_price?
    return false if Rails.env.test?

    !stripe_checkout_mode_free? &&
      (stripe_test_price_id.nil? ||
          stripe_live_price_id.nil? ||
          any_price_attributes_changed?
      )
  end

  def any_stripe_product_attributes_changed?
    saved_change_to_stripe_product_name? ||
      saved_change_to_stripe_product_description?
  end

  def create_or_update_stripe_product
    Stripe::CreateUpdateProductService.call(
      product: self
    )
  end

  def any_price_attributes_changed?
    saved_change_to_price_without_tax_cents ||
      saved_change_to_price_cents? ||
      saved_change_to_price_recurring_interval? ||
      saved_change_to_stripe_checkout_mode?
  end

  def create_stripe_price
    Stripe::CreatePriceService.call(
      product: self
    )
  end
end
