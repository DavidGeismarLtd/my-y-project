class AddProductToRegistrations < ActiveRecord::Migration[6.1]
  def change
    add_reference :registrations, :product, index: true

    Registration.find_each do |registration|
      session =  Session.find(registration.session_id)
      if session
        product = session.active_product
        if product
          registration.product = product
          registration.save(validate: false)
        end
      end
    end
  end
end
