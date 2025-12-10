class AddVisibleToSkillPrograms < ActiveRecord::Migration[6.1]
  def change
    add_column :programs_skills, :visible, :boolean, default: false
    return unless defined?(ProgramsSkill)
  end
end
