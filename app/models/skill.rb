class Skill < ApplicationRecord
  acts_as_tenant(:account)
  include Lms::Skill
  store_accessor :lms_data, :_id, :name, :author, :isMain
end
