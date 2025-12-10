class AddOrderToSteps < ActiveRecord::Migration[7.0]
  def change
    add_column :three_sixty_learning_steps, :order, :integer, null: false, default: 0
  end
end
