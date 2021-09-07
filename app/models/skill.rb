class Skill < ApplicationRecord
  acts_as_tenant(:account)
  has_many :programs_skills, dependent: :destroy
  include Lms::Skill
  store_accessor :lms_data, :_id, :name, :author, :isMain
  validates_length_of :yunoo_name, maximum: 14, allow_blank: true

  def self.find_by_name(name)
    where('(lms_data::jsonb->> ?) IN (?)', 'name', name)
  end

  def self.most_used(limit, tenant)
    if tenant
      Skill.where(
        id: ActiveRecord::Base.connection.execute(
          "SELECT programs_skills.skill_id,
           count(*) FROM programs_skills INNER JOIN
           programs ON programs_skills.program_id=programs.id
           WHERE programs.publication_status IN ( 'upcoming', 'published') AND programs_skills.account_id = #{tenant.id}
           GROUP BY skill_id ORDER BY count DESC".squish
        ).to_a.first(limit).map { |record| record['skill_id'] }
      )
    end
  end
end
