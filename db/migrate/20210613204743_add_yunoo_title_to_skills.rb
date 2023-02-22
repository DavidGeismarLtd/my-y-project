class AddYunooTitleToSkills < ActiveRecord::Migration[6.0]
  def change
    add_column :skills, :yunoo_name, :string
    # Skill.find_each do |skill|
    #   skill.yunoo_name = skill.lms_data['name'][0..13]
    #   skill.save
    # end
  end
end
