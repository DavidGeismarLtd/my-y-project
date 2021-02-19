class Product < ApplicationRecord
  include Sellsy
  before_create :create_sellsy_catalog_item

  belongs_to :item, polymorphic: true
  validates :price_in_cents, presence: true

  scope :for_sale, -> { where(deprecated: false) }

  def self.list_from_stripe
    Stripe.api_key = ENV.fetch('STRIPE_ACCOUNT_SECRET_KEY')
    Stripe::Product.list
  end

  def price_in_euros
    return price_in_cents / 100 if price_in_cents

    0
  end
end
