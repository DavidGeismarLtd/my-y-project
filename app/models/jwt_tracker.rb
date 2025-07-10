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
class JwtTracker < ApplicationRecord
  validates :jti, presence: true, uniqueness: true
end
