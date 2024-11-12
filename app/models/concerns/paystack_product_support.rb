# to merge into service with stripe product support
module PaystackProductSupport
  extend ActiveSupport::Concern
  included do
    attr_accessor :skip_sync_paystack

    # validate :online_payment_allowed_only_if_paystack_active
    after_save :sync_paystack_product, if: :should_sync_paystack_product?
    validates :paystack_product_description, length: { minimum: 5, maximum: 250 }, allow_blank: false,
                                             if: :should_have_paystack_product?
    validates :paystack_product_name, length: { minimum: 5, maximum: 250 }, allow_blank: false,
                                      if: :should_have_paystack_product?
  end

  def online_payment_allowed_only_if_paystack_active
    return unless allow_online_payment && !account.paystack_active

    errors.add(:allow_online_payment, 'Vous devez activer paystack pour accepter les paiements en ligne')
  end

  def sync_paystack_product
    return false if paystack_product_name.blank? || paystack_product_description.blank? || !account.paystack_active

    create_or_update_paystack_product if should_touch_paystack_product?

    create_or_update_paystack_plan if should_touch_paystack_plan?
  end

  def should_sync_paystack_product?
    return false if skip_sync_paystack

    return false unless account.payment_processor_paystack? && account.paystack_active

    return false if acquisition_mode_no_payment? && !invoice_request

    paystack_product_name.present? && paystack_product_description.present? && (allow_online_payment || invoice_request)
  end

  def should_touch_paystack_plan?
    account.paystack_active && allow_online_payment && acquisition_mode_subscription?
  end

  def should_have_paystack_product?
    account.paystack_active &&
      allow_online_payment &&
      paystack_acquisition_mode?
  end

  def paystack_acquisition_mode?
    !(acquisition_mode_free? || acquisition_mode.blank?)
  end

  def should_touch_paystack_product?
    return false if Rails.env.test?

    return false if learning_item_type == 'Session'

    (paystack_test_product_id.nil? ||
      paystack_live_product_id.nil? ||
      any_paystack_product_attributes_changed?)
  end

  def any_paystack_product_attributes_changed?
    saved_change_to_paystack_product_name? ||
      saved_change_to_paystack_product_description? ||
      any_price_attributes_changed?
  end

  def create_or_update_paystack_product
    Paystack::UpsertProductService.call(
      product: self
    )
  end

  def create_or_update_paystack_plan
    Paystack::UpsertPlanService.call(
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
end
