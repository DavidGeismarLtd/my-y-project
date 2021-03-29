class AddTenantToRegistrations < ActiveRecord::Migration[6.0]
  def change
    add_reference :registrations, :account, index: true
  end
end
