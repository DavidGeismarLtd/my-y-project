class Product < ApplicationRecord
  belongs_to :item, polymorphic: true
  validates :price_in_cents, presence: true
end
