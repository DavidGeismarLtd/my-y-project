class Skill < ApplicationRecord
  acts_as_tenant(:account)
  include Lms::Skill
end
