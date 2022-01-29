# == Schema Information
#
# Table name: products
#
#  id          :bigint           not null, primary key
#  deprecated  :boolean          default(FALSE)
#  free        :boolean          default(FALSE)
#  item_type   :string
#  price_cents :integer          default(0), not null
#  created_at  :datetime         not null
#  updated_at  :datetime         not null
#  account_id  :bigint
#  item_id     :integer
#
# Indexes
#
#  index_products_on_account_id  (account_id)
#
class Product < ApplicationRecord
  after_create :deprecate_predecessors
  monetize :price_cents
  acts_as_tenant(:account)
  belongs_to :account
  belongs_to :item, polymorphic: true
  has_many :future_sessions, -> { future_end_date }, class_name: 'Session'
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

  def add_to_cart_gtm_params
    {
      'event': 'addToCart',
      'ecommerce': {
        'currencyCode': account.shop.currency,
        'add': {
          'products': [gtm_params]
        }
      }
    }.to_json
  end

  def gtm_params
    {
      'name': item.yunoo_title,
      'id': id,
      'price': price.to_i,
      'brand': account.name,
      'category': item.skills.first.yunoo_name,
      'quantity': 1
    }
  end
end
