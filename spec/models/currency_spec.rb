# == Schema Information
#
# Table name: currencies
#
#  id           :bigint           not null, primary key
#  code         :string           not null
#  country_code :string           not null
#  name         :string           not null
#  created_at   :datetime         not null
#  updated_at   :datetime         not null
#
require 'rails_helper'

RSpec.describe Currency, type: :model do
  pending "add some examples to (or delete) #{__FILE__}"
end
