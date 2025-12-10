class AddLmsNameToThreeSixtyGroups < ActiveRecord::Migration[7.0]
  def change
    add_column :three_sixty_learning_groups, :lms_name, :string
  end
end
