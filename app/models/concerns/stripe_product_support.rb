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

    (stripe_product_id.nil? || any_stripe_product_attributes_changed?)
  end

  def should_create_stripe_price?
    return false if Rails.env.test?

    !stripe_checkout_mode_free? &&
      (stripe_price_id.nil? || any_price_attributes_changed?)
  end

  def any_stripe_product_attributes_changed?
    saved_change_to_stripe_product_name? ||
      saved_change_to_stripe_product_description?
  end

  def create_or_update_stripe_product
    if stripe_product_id
      update_stripe_product
    else
      create_stripe_product
    end
  end

  def any_price_attributes_changed?
    saved_change_to_price_without_tax_cents ||
      saved_change_to_price_cents? ||
      saved_change_to_price_recurring_interval? ||
      saved_change_to_stripe_checkout_mode?
  end

  def create_stripe_product
    stripe_product = Stripe::Product.create(
      stripe_product_params,
      { stripe_account: account.stripe_account['id'] }
    )
    update_column('stripe_product_id', stripe_product.id)
  end

  def create_stripe_price
    stripe_price = Stripe::Price.create(
      stripe_price_params,
      { stripe_account: account.stripe_account['id'] }
    )
    update_column('stripe_price_id', stripe_price.id)
  end

  def update_stripe_product
    Stripe::Product.update(
      stripe_product_id,
      stripe_product_params,
      { stripe_account: account.stripe_account['id'] }
    )
  end

  def stripe_price_params
    return base_stripe_price_params unless stripe_checkout_mode_subscription?

    base_stripe_price_params.merge(subscription_stripe_price_params)
  end

  def base_stripe_price_params
    {
      unit_amount: price_cents,
      currency: account.shop.currency,
      product: stripe_product_id,
      tax_behavior: tax_behavior
    }
  end

  def tax_behavior
    return 'exclusive' if price_without_tax_cents.positive?

    'inclusive'
  end

  def subscription_stripe_price_params
    { recurring: { interval: price_recurring_interval } }
  end

  def stripe_product_params
    {
      name: stripe_product_name,
      description: stripe_product_description,
      images: [decorate.image_cover_url_with_fallbacks],
      url: Rails.application.routes.url_helpers.product_url(
        self,
        locale: account.default_locale,
        host: account.domain,
        domain: account.domain,
        subdomain: account.subdomain,
        port: Rails.env.development? ? 3000 : nil
      )
    }
  end
end
