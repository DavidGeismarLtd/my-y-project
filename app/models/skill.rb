class Skill < ApplicationRecord
  acts_as_tenant(:account)
  has_many :programs_skills, dependent: :destroy
  include Lms::Skill
  store_accessor :lms_data, :_id, :name, :author, :isMain

  def self.find_by_name(name)
    where('(lms_data::jsonb->> ?) IN (?)', 'name', name)
  end

  def self.most_used(limit)
    Skill.where(
      id: ActiveRecord::Base.connection.execute(
        'SELECT programs_skills.skill_id, count(*) FROM programs_skills GROUP BY skill_id ORDER BY count DESC'
      ).to_a.first(limit).map { |record| record['skill_id'] }
    )
  end
end
