class RenameProgramSkillsLearningItemsSkills < ActiveRecord::Migration[6.1]
  include ActiveRecord::Sanitization::ClassMethods

  def change
    add_reference :programs_skills, :learning_item, polymorphic: true, index: true
    rename_table :programs_skills, :learning_items_skills
  end
end
