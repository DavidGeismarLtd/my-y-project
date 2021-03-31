class Product < ApplicationRecord
  acts_as_tenant(:account)
  belongs_to :account
  include StripeResource::Product
  belongs_to :item, polymorphic: true, optional: true
  has_many :prices

  scope :for_sale, -> { where(deprecated: false) }

  def price_in_euros
    return price_in_cents / 100 if price_in_cents

    0
  end

  def deprecate_predecessors
    Product
      .where.not(id: id)
      .where(
        item_type: item.class.to_s,
        item_id: item.id
      )
      .update_all(
        deprecated: true
      )
  end
end
