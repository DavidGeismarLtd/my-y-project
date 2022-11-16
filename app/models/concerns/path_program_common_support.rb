module PathProgramCommonSupport
  extend ActiveSupport::Concern
  include SkillsSupport
  included do
    validates :lms_id, presence: true, uniqueness: { scope: :account_id }
    belongs_to :author, optional: true
    acts_as_tenant(:account)
    belongs_to :account
    has_many :products, as: :learning_item, dependent: :destroy
  end

  def categories_for_gtm
    visible_learning_items_skills.map do |program_skill|
      program_skill.skill.yunoo_name
    end.join(', ')
  end
end
