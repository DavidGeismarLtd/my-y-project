module StripeProductSupport
  extend ActiveSupport::Concern
  included do
    attr_accessor :skip_sync_payment_processor

    validate :online_payment_allowed_only_if_stripe_active
    after_save :sync_stripe_product_price, if: :should_sync_stripe_product?
    validates :stripe_product_description, length: { minimum: 5, maximum: 250 }, allow_blank: false,
                                           if: :should_have_stripe_product?
    validates :stripe_product_name, length: { minimum: 5, maximum: 250 }, allow_blank: false,
                                    if: :should_have_stripe_product?
  end

  def online_payment_allowed_only_if_stripe_active
    return unless allow_online_payment && !account.stripe_active

    errors.add(:allow_online_payment, 'Vous devez activer Stripe pour accepter les paiements en ligne')
  end

  def sync_stripe_product_price
    return false if stripe_product_name.blank? || stripe_product_description.blank? || !account.stripe_active

    create_or_update_stripe_product if should_touch_stripe_product?
    create_stripe_price if should_create_stripe_price?
  end

  def should_sync_stripe_product?
    return false if skip_sync_payment_processor

    return false unless account.payment_processor_stripe? && account.stripe_active

    return false if acquisition_mode_no_payment? && !invoice_request

    stripe_product_name.present? && stripe_product_description.present? && (allow_online_payment || invoice_request)
  end

  def should_have_stripe_product?
    account.stripe_active? &&
      allow_online_payment &&
      stripe_acquisition_mode?
  end

  def stripe_acquisition_mode?
    !(acquisition_mode_free? || acquisition_mode.blank?)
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

    # return false if acquisition_mode_tiered?

    !acquisition_mode_free? &&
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
    saved_change_to_default_price_without_tax_cents ||
      saved_change_to_default_price_with_tax_cents? ||
      saved_change_to_price_recurring_interval? ||
      saved_change_to_acquisition_mode? ||
      saved_change_to_price_cents_currencies? ||
      saved_change_to_price_tiers?
  end

  def create_stripe_price
    Stripe::CreatePriceService.call(
      product: self
    )
  end
end
