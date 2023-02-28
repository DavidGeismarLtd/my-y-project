# == Schema Information
#
# Table name: frequently_asked_questions
#
#  id         :bigint           not null, primary key
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  account_id :bigint           not null
#
# Indexes
#
#  index_frequently_asked_questions_on_account_id  (account_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#
class FrequentlyAskedQuestion < ApplicationRecord
  include Tenantable
  # translations
  translates :content, type: :text, fallback_proc: proc {
    ActsAsTenant.current_tenant&.default_locale&.to_sym
  }, ransack: false
  translates :yunoo_title, type: :string, fallback_proc: proc {
    ActsAsTenant.current_tenant&.default_locale&.to_sym
  }, ransack: false
  # associations
  has_many :frequently_asked_questions_products, dependent: :destroy
  has_many :products, through: :frequently_asked_questions_products
end
