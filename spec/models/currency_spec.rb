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
  it 'should persist a currency in DB' do
    expect { create(:currency) }.to change { Currency.count }.by(1)
  end
end
