# == Schema Information
#
# Table name: line_items
#
#  id                      :bigint           not null, primary key
#  currency                :string
#  description             :string
#  line_itemable_type      :string
#  quantity                :integer
#  total_without_tax_cents :integer
#  vat_rate                :decimal(, )
#  created_at              :datetime         not null
#  updated_at              :datetime         not null
#  account_id              :bigint           not null
#  line_itemable_id        :bigint
#  product_id              :bigint
#
# Indexes
#
#  index_invoice_items_on_line_itemable  (line_itemable_type,line_itemable_id)
#  index_line_items_on_product_id        (product_id)
#
# Foreign Keys
#
#  fk_rails_...  (product_id => products.id)
#
class LineItem < ApplicationRecord
  include Tenantable
  belongs_to :product
  belongs_to :line_itemable, polymorphic: true
  validates :quantity, presence: true, numericality: { greater_than: 0 }

  monetize :total_without_tax_cents, allow_nil: true

  def purchasable?
    product.purchasable?
  end
  
  def compute_total!
    self.total_without_tax_cents = product.default_price_without_tax_cents * quantity
  end
end
