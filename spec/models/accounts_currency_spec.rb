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

require 'rails_helper'

RSpec.describe AccountsCurrency, type: :model do
  it { should belong_to(:account) }
  it { should belong_to(:currency) }
  before do
    I18n.locale = :en
  end
  it 'validates uniqueness of account_id scoped to currency_id' do
    account = create(:account)
    currency = create(:currency)

    # Creating the first record should be valid
    create(:accounts_currency, account:, currency:)

    # Creating a duplicate record should be invalid
    duplicate_record = build(:accounts_currency, account:, currency:)
    expect(duplicate_record).not_to be_valid
    expect(duplicate_record.errors[:account_id]).to include('has already been taken')
  end

  context 'when account uses Paystack as the payment processor' do
    let(:account) { create(:account, payment_processor: 'paystack') }
    let(:currency) { create(:currency, code: 'ZAR') } # Assume ZAR is not an allowed Paystack currency

    before do
      stub_const('Account::PAYSTACK_ALLOWED_CURRENCIES', %w[USD NGN GHS])
    end

    it 'is invalid if the currency is not allowed by Paystack' do
      accounts_currency = build(:accounts_currency, account:, currency:)
      expect(accounts_currency).not_to be_valid
      expect(accounts_currency.errors[:currency]).to include(
        'is invalid for Paystack. Only USD, NGN, GHS are allowed.'
      )
    end
  end
end
