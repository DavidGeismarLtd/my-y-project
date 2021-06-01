class Skill < ApplicationRecord
  acts_as_tenant(:account)
  include Lms::Skill
  store_accessor :lms_data, :_id, :name, :author, :isMain

  def self.find_by_name(name)
    where('(lms_data::jsonb->> ?) IN (?)', 'name', name)
  end
end
