class AddVisibleToThreeSixtyLearningSteps < ActiveRecord::Migration[7.0]
  def change
    add_column :three_sixty_learning_steps, :visible, :boolean, default: true
  end
end
