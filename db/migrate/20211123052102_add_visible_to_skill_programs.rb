class AddVisibleToSkillPrograms < ActiveRecord::Migration[6.1]
  def change
    add_column :programs_skills, :visible, :boolean, default: false
    return unless defined?(ProgramsSkill)

    # ProgramsSkill.find_each do |program_skill|
    #   program_skill.update(
    #     visible: true
    #   )
    # end
  end
end
