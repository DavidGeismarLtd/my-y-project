class AddGoalsToPrograms < ActiveRecord::Migration[6.0]
  def change
    add_column :programs, :goals, :text
  end
end
