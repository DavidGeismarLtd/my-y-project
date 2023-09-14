class AddOrderToSteps < ActiveRecord::Migration[7.0]
  def change
    add_column :three_sixty_learning_steps, :order, :integer, null: false, default: 0
    # ThreeSixtyLearning::Path.find_each do |path|
    #   path.lms_data['steps'].each_with_index do |step, index|
    #     ThreeSixtyLearning::Step.find_by(
    #       path_id: path.id,
    #       lms_id: step['_id']
    #     )&.update(order: index)
    #   end
    # end
  end
end
