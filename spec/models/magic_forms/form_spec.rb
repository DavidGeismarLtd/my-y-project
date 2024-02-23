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
require 'rails_helper'

RSpec.describe MagicForms::Form, type: :model do
  pending "add some examples to (or delete) #{__FILE__}"
end
