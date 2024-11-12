# == Schema Information
#
# Table name: accounts_currencies
#
#  id          :bigint           not null, primary key
#  default     :boolean          default(FALSE), not null
#  created_at  :datetime         not null
#  updated_at  :datetime         not null
#  account_id  :bigint           not null
#  currency_id :bigint           not null
#
# Indexes
#
#  index_accounts_currencies_on_account_id                  (account_id)
#  index_accounts_currencies_on_account_id_and_currency_id  (account_id,currency_id) UNIQUE
#  index_accounts_currencies_on_currency_id                 (currency_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (currency_id => currencies.id)
#
class AccountsCurrency < ApplicationRecord
  belongs_to :account
  belongs_to :currency
  validates :account_id, uniqueness: { scope: :currency_id }

  validate :validate_paystack_currency, if: -> { account&.payment_processor_paystack? }

  private

  def validate_paystack_currency
    allowed_currencies = Account::PAYSTACK_ALLOWED_CURRENCIES
    return if allowed_currencies.include?(currency.code)

    errors.add(:currency, "is invalid for Paystack. Only #{allowed_currencies.join(', ')} are allowed.")
  end
end
