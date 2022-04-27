class AddProductToRegistrations < ActiveRecord::Migration[6.1]
  def change
    add_reference :registrations, :product, index: true
  end
end
