class RenameSkills < ActiveRecord::Migration[7.0]
  def change
    rename_table :three_sixty_learning_skills, :skills
    add_column :skills, :lms_source, :string

    Skill.update_all(lms_source: 'three_sixty_learning')
  end
end
