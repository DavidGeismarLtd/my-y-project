class AddStripeModeToAccounts < ActiveRecord::Migration[6.0]
  def change
    add_column :accounts, :stripe_mode, :string, default: 'test'
  end
end
