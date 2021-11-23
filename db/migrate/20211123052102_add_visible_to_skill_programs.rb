class AddVisibleToSkillPrograms < ActiveRecord::Migration[6.1]
  def change
    add_column :programs_skills, :visible, :boolean, default: false
    ProgramsSkill.find_each do |program_skill|
      program_skill.update(
        visible: true
      )
    end
  end
end
