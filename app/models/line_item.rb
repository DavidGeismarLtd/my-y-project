# == Schema Information
#
# Table name: line_items
#
#  id                 :bigint           not null, primary key
#  learners           :jsonb
#  line_itemable_type :string
#  quantity           :integer
#  created_at         :datetime         not null
#  updated_at         :datetime         not null
#  account_id         :bigint           not null
#  line_itemable_id   :bigint
#  product_id         :bigint           not null
#
# Indexes
#
#  index_line_items_on_account_id     (account_id)
#  index_line_items_on_line_itemable  (line_itemable_type,line_itemable_id)
#  index_line_items_on_product_id     (product_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (product_id => products.id)
#
class LineItem < ApplicationRecord
  include Tenantable
  belongs_to :product
  belongs_to :line_itemable, polymorphic: true
  validates :quantity, presence: true, numericality: { greater_than: 0 }
end
