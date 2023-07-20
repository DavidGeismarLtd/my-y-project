# == Schema Information
#
# Table name: frequently_asked_questions
#
#  id         :bigint           not null, primary key
#  identifier :string
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  account_id :bigint           not null
#
# Indexes
#
#  index_frequently_asked_questions_on_account_id                 (account_id)
#  index_frequently_asked_questions_on_identifier_and_account_id  (identifier,account_id) UNIQUE
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#
class FrequentlyAskedQuestion < ApplicationRecord
  include Tenantable
  # translations
  translates :content, type: :text, ransack: false
  translates :yunoo_title, type: :string, ransack: false
  # associations
  has_many :frequently_asked_questions_products, dependent: :destroy
  has_many :products, through: :frequently_asked_questions_products
  validates :identifier, presence: true, uniqueness: { scope: :account_id }, length: { maximum: 30 }
end
