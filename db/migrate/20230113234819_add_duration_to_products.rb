class AddDurationToProducts < ActiveRecord::Migration[6.1]
  def change
    add_column :products, :duration_in_hours, :integer, default: 0
    add_column :products, :duration_in_minutes, :integer, default: 0
    # Product.find_each do |product|
    #   if product.three_sixty_learning_program
    #     product.update_columns(
    #       duration_in_hours: product.three_sixty_learning_program.duration_in_hours,
    #       duration_in_minutes: product.three_sixty_learning_program.duration_in_minutes
    #     )
    #   end
    # end
    # Course.where(duration_in_hours: nil).update_all(duration_in_hours: 0)
    # Course.where(duration_in_minutes: nil).update_all(duration_in_minutes: 0)
  end
end
