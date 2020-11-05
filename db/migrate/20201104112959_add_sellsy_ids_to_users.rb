class AddSellsyIdsToUsers < ActiveRecord::Migration[6.0]
  def change
    add_column :users, :sellsy_contact_id, :string
    add_column :users, :sellsy_client_id, :string
  end
end
