# == Schema Information
#
# Table name: jwt_trackers
#
#  id         :bigint           not null, primary key
#  jti        :string
#  used_at    :datetime
#  created_at :datetime         not null
#  updated_at :datetime         not null
#
FactoryBot.define do
  factory :jwt_tracker do
    jti { 'MyString' }
    used_at { '2024-10-01 11:04:31' }
  end
end
