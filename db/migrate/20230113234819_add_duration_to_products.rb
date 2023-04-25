class AddDurationToProducts < ActiveRecord::Migration[6.1]
  def change
    add_column :products, :duration_in_hours, :integer, default: 0
    add_column :products, :duration_in_minutes, :integer, default: 0
    # Product.find_each do |product|
    #   if product.program
    #     product.update_columns(
    #       duration_in_hours: product.program.duration_in_hours,
    #       duration_in_minutes: product.program.duration_in_minutes
    #     )
    #   end
    # end
    # Course.where(duration_in_hours: nil).update_all(duration_in_hours: 0)
    # Course.where(duration_in_minutes: nil).update_all(duration_in_minutes: 0)
  end
end
