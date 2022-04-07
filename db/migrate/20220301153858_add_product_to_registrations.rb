class AddProductToRegistrations < ActiveRecord::Migration[6.1]
  def change
    add_reference :registrations, :product, index: true

    Registration.find_each do |registration|
      session =  Session.find(registration.session_id)
      if session
        product = Product.find_by(
          learning_item_type: 'Product',
          learning_item_id: session.program.id,
          deprecated: false
        )
        if product
          registration.product = product
          registration.save(validate: false)
        end
      end
    end
  end
end
