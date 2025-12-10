class AddYunooTitleToSkills < ActiveRecord::Migration[6.0]
  def change
    add_column :skills, :yunoo_name, :string
  end
end
