class MigrateArgumentsArgumentable < ActiveRecord::Migration[6.1]
  def change
    # ArgumentsArgumentable.where(argumentable_type: 'Program').find_each do |argument_argumentable|
    #   program = Program.find(argument_argumentable.argumentable_id)
    #   product = Product.find_by(
    #     learning_item_type: 'Program',
    #     learning_item_id: program.id,
    #     deprecated: false
    #   )
    #   if product
    #     argument_argumentable.update(
    #       argumentable_type: 'Product',
    #       argumentable_id: product.id
    #     )
    #   end
    # end
  end
end
# almost the same as some argumentable are sessions
# ArgumentsArgumentable.where(argumentable_type: 'Product').count == ArgumentsArgumentable.count
