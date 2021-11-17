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
#  user_id                 :bigint
#
# Indexes
#
#  index_payment_transactions_on_account_id  (account_id)
#  index_payment_transactions_on_shop_id     (shop_id)
#  index_payment_transactions_on_user_id     (user_id)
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
  has_one :invoice, dependent: :destroy
end
