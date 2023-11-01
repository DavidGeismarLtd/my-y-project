# == Schema Information
#
# Table name: quotes
#
#  id              :bigint           not null, primary key
#  city            :string
#  company_name    :string
#  country         :string
#  email           :string
#  first_name      :string
#  last_name       :string
#  line_1          :string
#  line_2          :string
#  phone           :string
#  phone_number    :string
#  postal_code     :string
#  status          :string
#  stripe_data     :jsonb
#  tax_number      :string
#  created_at      :datetime         not null
#  updated_at      :datetime         not null
#  account_id      :bigint           not null
#  stripe_quote_id :string
#  user_id         :bigint
#
# Indexes
#
#  index_quotes_on_account_id  (account_id)
#  index_quotes_on_user_id     (user_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (user_id => users.id)
#
require 'rails_helper'

RSpec.describe Quote, type: :model do
  pending "add some examples to (or delete) #{__FILE__}"
end
