class AddRiseUpCompanyIdToAccounts < ActiveRecord::Migration[7.2]
  def change
    add_column :accounts, :rise_up_company_id, :string, null: true, comment: 'ID of the Rise Up company associated with the account'
    add_index :accounts, :rise_up_company_id, unique: true, name: 'index_accounts_on_rise_up_company_id'
  end
end
