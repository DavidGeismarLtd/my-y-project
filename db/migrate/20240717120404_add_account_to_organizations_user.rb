class AddAccountToOrganizationsUser < ActiveRecord::Migration[7.0]
  def change
    add_reference :organizations_users, :account, foreign_key: true
    change_column_null :organizations_users, :account_id, false
  end
end
