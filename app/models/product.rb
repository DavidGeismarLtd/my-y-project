class Product < ApplicationRecord
  after_create :deprecate_predecessors
  monetize :price_cents
  acts_as_tenant(:account)
  belongs_to :account
  belongs_to :item, polymorphic: true
  scope :for_sale, -> { where(deprecated: false) }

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
