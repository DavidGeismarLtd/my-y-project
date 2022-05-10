class AddBusinessManagerIdToUsers < ActiveRecord::Migration[6.1]
  def change
    add_reference :users, :business_manager, index: true
  end
end
