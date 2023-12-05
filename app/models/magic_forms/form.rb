# == Schema Information
#
# Table name: magic_forms_forms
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
#  index_magic_forms_forms_on_account_id  (account_id)
#  index_magic_forms_forms_on_name        (name) UNIQUE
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
