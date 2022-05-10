class AddBusinessManagerIdToRegistrations < ActiveRecord::Migration[6.1]
  def change
    add_reference :registrations, :business_manager, index: true
  end
end
