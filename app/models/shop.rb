# == Schema Information
#
# Table name: shops
#
#  id                           :bigint           not null, primary key
#  currency                     :string
#  current_month_revenue        :integer          default(0)
#  default                      :boolean          default(FALSE)
#  locale                       :string
#  payment_config               :jsonb            not null
#  total_application_fee_amount :integer          default(0)
#  total_revenue                :integer          default(0)
#  created_at                   :datetime         not null
#  updated_at                   :datetime         not null
#  account_id                   :bigint           not null
#
# Indexes
#
#  index_shops_on_account_id  (account_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#
class Shop < ApplicationRecord
  acts_as_tenant(:account)
  belongs_to :account
  has_many :payment_transactions, dependent: :destroy

  validates :locale, uniqueness: { scope: :account_id }
  validates :currency, presence: true
  validate :single_shop_per_account, on: :create
  validate :prevent_update_currency_after_first_transaction, on: :update
  validate :single_default_shop
  # Check how to do that
  def prevent_update_currency_after_first_transaction
    if payment_transactions.count > 0 && currency_changed?
      errors.add(
        :prevent_update_currency_after_first_transaction,
        I18n.t(
          'activerecord.errors.models.shop.prevent_update_currency_after_first_transaction'
        )
      )
    end
  end

  def single_default_shop
    # checking if it is not the default shop already
    return unless account.default_shop && default && !account.default_shop.id = id

    errors.add(
      :single_default_shop_per_account,
      I18n.t(
        'activerecord.errors.models.shop.single_default_shop_per_account'
      )
    )
  end

  def current_month_summed_transactions
    payment_transactions.where(
      created_at: DateTime.now.beginning_of_month..Time.now
    ).pluck(:amount).sum || 0
  end

  def single_shop_per_account
    return if account.shops.count <= 0

    errors.add(
      :max_account,
      I18n.t(
        'activerecord.errors.models.shop.single_shop_per_account'
      )
    )
  end
end
