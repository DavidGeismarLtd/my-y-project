# == Schema Information
#
# Table name: payment_transactions
#
#  id                                   :bigint           not null, primary key
#  application_fee_amount               :integer
#  stripe_checkout_session              :jsonb            not null
#  stripe_payment_intent                :jsonb
#  total_discount_cents                 :integer          default(0), not null
#  total_discount_currency              :string           default("EUR"), not null
#  total_tax_cents                      :integer          default(0), not null
#  total_tax_currency                   :string           default("EUR"), not null
#  total_with_tax_and_discount_cents    :integer          default(0), not null
#  total_with_tax_and_discount_currency :string           default("EUR"), not null
#  total_with_tax_cents                 :integer
#  total_without_tax_cents              :integer          default(0), not null
#  total_without_tax_currency           :string           default("EUR"), not null
#  created_at                           :datetime         not null
#  updated_at                           :datetime         not null
#  account_id                           :bigint           not null
#  shop_id                              :bigint           not null
#  stripe_checkout_session_id           :string
#  stripe_event_id                      :bigint
#  user_id                              :bigint
#
# Indexes
#
#  index_payment_transactions_on_account_id                  (account_id)
#  index_payment_transactions_on_shop_id                     (shop_id)
#  index_payment_transactions_on_stripe_checkout_session_id  (stripe_checkout_session_id)
#  index_payment_transactions_on_stripe_event_id             (stripe_event_id) UNIQUE
#  index_payment_transactions_on_user_id                     (user_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (shop_id => shops.id)
#

class PaymentTransaction < ApplicationRecord
  monetize(
    :total_with_tax_and_discount_cents,
    :total_with_tax_cents,
    :total_without_tax_cents,
    :total_tax_cents,
    :total_discount_cents
  )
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
    # pass index + pass discount potentially
    products.map do |product|
      {
        item_id: product.id,
        item_name: product.yunoo_title,
        currency: product.account.shop.currency,
        item_category: product.categories_for_gtm,
        price: product.price_cents / 100.0,
        quantity: 1
      }
    end
  end

  def products
    Product.where(
      id: product_ids
    )
  end

  def product_ids
    JSON.parse(stripe_checkout_session['metadata']['products']).pluck('product_id')
  end

  def line_items
    stripe_checkout_session.line_items.data
  end
end
