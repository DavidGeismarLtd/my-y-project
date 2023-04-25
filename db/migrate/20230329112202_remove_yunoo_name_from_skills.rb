class RemoveYunooNameFromSkills < ActiveRecord::Migration[7.0]
  def change
    remove_column :skills, :yunoo_name, :string
  end
end
