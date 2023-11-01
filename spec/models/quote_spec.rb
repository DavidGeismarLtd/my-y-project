# == Schema Information
#
# Table name: quotes
#
#  id              :bigint           not null, primary key
#  company_name    :string
#  email           :string
#  first_name      :string
#  last_name       :string
#  phone_number    :string
#  status          :string
#  stripe_data     :jsonb
#  created_at      :datetime         not null
#  updated_at      :datetime         not null
#  account_id      :bigint           not null
#  stripe_quote_id :string
#
# Indexes
#
#  index_quotes_on_account_id  (account_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#
require 'rails_helper'

RSpec.describe Quote, type: :model do
  pending "add some examples to (or delete) #{__FILE__}"
end
