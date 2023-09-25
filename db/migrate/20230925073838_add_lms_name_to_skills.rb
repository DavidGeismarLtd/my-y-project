class AddLmsNameToSkills < ActiveRecord::Migration[7.0]
  def change
    add_column :skills, :lms_name, :string
  end
end
