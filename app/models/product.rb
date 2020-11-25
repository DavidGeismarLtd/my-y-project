class Product < ApplicationRecord
  belongs_to :item, polymorphic: true
  validates :price_in_cents, presence: true

  scope :for_sale, -> { where(deprecated: false) }

  def price_in_euros
    price_in_cents / 100
  end
end
