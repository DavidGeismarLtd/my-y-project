class Product < ApplicationRecord
  include StripeResource::Product
  belongs_to :item, polymorphic: true, optional: true
  has_many :prices

  scope :for_sale, -> { where(deprecated: false) }

  def price_in_euros
    return price_in_cents / 100 if price_in_cents

    0
  end
end
