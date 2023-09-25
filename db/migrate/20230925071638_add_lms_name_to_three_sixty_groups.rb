class AddLmsNameToThreeSixtyGroups < ActiveRecord::Migration[7.0]
  def change
    add_column :three_sixty_learning_groups, :lms_name, :string
    ThreeSixtyLearning::Group.find_each do |group|
      group.update!(lms_name: group.name)
    end
  end
end
