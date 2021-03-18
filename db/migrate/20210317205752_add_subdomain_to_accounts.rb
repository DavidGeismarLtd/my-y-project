class AddSubdomainToAccounts < ActiveRecord::Migration[6.0]
  def change
    add_column :accounts, :subdomain, :string
  end
end
