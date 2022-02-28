class MigrateArgumentsArgumentable < ActiveRecord::Migration[6.1]
  def change
    ArgumentsArgumentable.where(argumentable_type: 'Program').find_each do |argument_argumentable|
      p = Program.find(argument_argumentable.argumentable_id)
      if p.active_product
        argument_argumentable.update(
          argumentable_type: 'Product',
          argumentable_id: p.active_product.id
        )
      end
    end
  end
end
