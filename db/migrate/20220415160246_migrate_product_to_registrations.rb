class MigrateProductToRegistrations < ActiveRecord::Migration[6.1]
  def change
    # Registration.find_each do |registration|
    #   session = Session.find(registration.session_id)
    #   if session
    #     product = Product.find_by(
    #       learning_item_type: 'Program',
    #       learning_item_id: session.program.id,
    #       deprecated: false
    #     )
    #     registration.update_columns(
    #       product_id: product.id
    #     ) if product
    #   end
    # end
  end
end

# how to test
# all registrations should have a product
# unless a registration has no session
# Registration.count == Registration.where.not(product_id: nil).count
