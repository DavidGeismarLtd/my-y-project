# == Schema Information
#
# Table name: accounts_languages
#
#  id          :bigint           not null, primary key
#  is_default  :boolean          default(FALSE), not null
#  created_at  :datetime         not null
#  updated_at  :datetime         not null
#  account_id  :bigint           not null
#  language_id :bigint           not null
#
# Indexes
#
#  index_accounts_languages_on_account_id                  (account_id)
#  index_accounts_languages_on_account_id_and_language_id  (account_id,language_id) UNIQUE
#  index_accounts_languages_on_language_id                 (language_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (language_id => languages.id)
#
require 'rails_helper'

RSpec.describe AccountsLanguage, type: :model do
  describe 'Associations' do
    it { should belong_to(:language) }
    it { should belong_to(:account) }
  end

  describe 'Validations' do
    let(:account1) { create(:account, subdomain: 'subdomain-1') }
    let(:account2) { create(:account, subdomain: 'subdomain-2') }
    let(:language1) { create(:language) }
    let(:language2) { create(:language) }

    before do
      I18n.locale = :en
    end

    it 'validates uniqueness of language within the scope of account' do
      create(:accounts_language, account: account1, language: language1)
      new_record = build(:accounts_language, account: account1, language: language1)

      expect(new_record).not_to be_valid
      expect(new_record.errors[:language]).to include('has already been taken')
    end

    it 'allows different accounts to have the same language' do
      create(:accounts_language, account: account1, language: language1)
      new_record = build(:accounts_language, account: account2, language: language1)

      expect(new_record).to be_valid
    end

    it 'validates uniqueness of account within the scope of is_default' do
      create(:accounts_language, account: account1, language: language1, is_default: true)
      new_record = build(:accounts_language, account: account1, language: language2, is_default: true)

      expect(new_record).not_to be_valid
      expect(new_record.errors[:account]).to include('has already been taken')
    end

    it 'allows multiple non-default languages for the same account' do
      create(:accounts_language, account: account1, language: language1, is_default: false)
      new_record = build(:accounts_language, account: account1, language: language2, is_default: false)

      expect(new_record).to be_valid
    end
  end
end
