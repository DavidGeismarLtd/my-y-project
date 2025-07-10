# == Schema Information
#
# Table name: magic_forms_forms
#
#  id         :bigint           not null, primary key
#  config     :jsonb
#  name       :string           not null
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  account_id :bigint           not null
#
# Indexes
#
#  index_forms_on_name_and_account_id     (name,account_id) UNIQUE
#  index_magic_forms_forms_on_account_id  (account_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#
module MagicForms
  class Form < ApplicationRecord
    include Tenantable
    validates :name, presence: true, uniqueness: { scope: :account_id }
    def self.table_name_prefix
      'magic_forms_'
    end
  end
end
