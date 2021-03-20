class AddAccountOwnerIdToAccounts < ActiveRecord::Migration[6.0]
  def change
    add_column :accounts, :account_owner_id, :integer
    add_column :accounts, :email, :string
    add_index :accounts, :account_owner_id
  end
end
