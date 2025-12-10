class AddPolymorphicLearningItemToRegistrations < ActiveRecord::Migration[6.1]
  def change
    add_reference :registrations, :learning_item, polymorphic: true, index: true
  end
end
