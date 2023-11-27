# == Schema Information
#
# Table name: forms
#
#  id         :bigint           not null, primary key
#  config     :jsonb
#  name       :string
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  account_id :bigint           not null
#
# Indexes
#
#  index_forms_on_account_id  (account_id)
#  index_forms_on_name        (name) UNIQUE
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#
class Form < ApplicationRecord
  include Tenantable

  has_many :form_results, dependent: :destroy

  validates :name, presence: true, uniqueness: true
  validates :config, presence: true
end
