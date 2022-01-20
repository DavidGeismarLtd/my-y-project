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

  def associated_session
    return item if item.is_a?(Session)

    return item.open_for_registrations_session if item.is_a?(Program) && item.session_subscription_mode_unique?
  end
end
