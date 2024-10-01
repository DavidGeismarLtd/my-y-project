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
require 'rails_helper'

RSpec.describe JwtTracker, type: :model do
  pending "add some examples to (or delete) #{__FILE__}"
end
