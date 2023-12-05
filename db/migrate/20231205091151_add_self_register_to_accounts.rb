class AddSelfRegisterToAccounts < ActiveRecord::Migration[7.0]
  def change
    add_column :accounts, :self_register, :boolean, default: false
    add_column :accounts, :stripe_payment_data, :jsonb
  end
end
