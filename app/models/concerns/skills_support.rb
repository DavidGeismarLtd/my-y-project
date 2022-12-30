module SkillsSupport
  extend ActiveSupport::Concern

  included do
    has_many :learning_items_skills, as: :learning_item, dependent: :destroy
    has_many :skills, through: :learning_items_skills, as: :learning_item
  end

  def visible_learning_items_skills
    learning_items_skills.visible
  end
end
