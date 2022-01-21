# == Schema Information
#
# Table name: payment_links_products
#
#  id              :bigint           not null, primary key
#  created_at      :datetime         not null
#  updated_at      :datetime         not null
#  account_id      :bigint           not null
#  payment_link_id :bigint           not null
#  product_id      :bigint           not null
#
# Indexes
#
#  index_payment_links_products_on_account_id       (account_id)
#  index_payment_links_products_on_payment_link_id  (payment_link_id)
#  index_payment_links_products_on_product_id       (product_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (payment_link_id => payment_links.id)
#  fk_rails_...  (product_id => products.id)
#
class PaymentLinksProduct < ApplicationRecord
  acts_as_tenant(:account)

  belongs_to :account
  belongs_to :payment_link
  belongs_to :product

  def session_automation
    item = product.item
    return item if item.is_a?(Session)

    return item.open_for_registration_session if item.is_a?(Program)
  end
end
