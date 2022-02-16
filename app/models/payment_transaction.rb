# == Schema Information
#
# Table name: payment_transactions
#
#  id                      :bigint           not null, primary key
#  amount                  :integer
#  application_fee_amount  :integer
#  stripe_checkout_session :jsonb            not null
#  stripe_payment_intent   :jsonb            not null
#  created_at              :datetime         not null
#  updated_at              :datetime         not null
#  account_id              :bigint           not null
#  shop_id                 :bigint           not null
#  stripe_event_id         :bigint
#  user_id                 :bigint
#
# Indexes
#
#  index_payment_transactions_on_account_id       (account_id)
#  index_payment_transactions_on_shop_id          (shop_id)
#  index_payment_transactions_on_stripe_event_id  (stripe_event_id) UNIQUE
#  index_payment_transactions_on_user_id          (user_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (shop_id => shops.id)
#
class PaymentTransaction < ApplicationRecord
  acts_as_tenant(:account)
  belongs_to :account
  belongs_to :shop
  belongs_to :user
  belongs_to :stripe_event
  has_one :invoice, dependent: :destroy
  has_many :registrations, dependent: :nullify

  def total_amount_with_tax
    ActionController::Base.helpers.humanized_money_with_symbol(stripe_checkout_session['amount_total'].to_i / 100)
  end

  def total_amount_without_tax
    ActionController::Base.helpers.humanized_money_with_symbol(stripe_checkout_session['amount_subtotal'].to_i / 100)
  end

  def total_amount_tax
    ActionController::Base.helpers.humanized_money_with_symbol(stripe_checkout_session['total_details']['amount_tax'].to_i / 100)
  end

  def total_amount_discount
    ActionController::Base.helpers.humanized_money_with_symbol(stripe_checkout_session['total_details']['amount_discount'].to_i / 100)
  end

  def build_products_for_gtm
    products = []
    Product.where(
      id: stripe_checkout_session['metadata']['product_ids'].split(',')
    ).each do |product|
      products.push({
                      product_title: product.item.yunoo_title,
                      product_price: product.price_cents
                    })
    end
    products
  end
end
