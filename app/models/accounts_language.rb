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
class AccountsLanguage < ApplicationRecord
  belongs_to :language
  belongs_to :account

  validates :language, uniqueness: { scope: :account_id }
  validates :account, uniqueness: { scope: :is_default, if: :is_default? }

  def is_default?
    is_default
  end
end
