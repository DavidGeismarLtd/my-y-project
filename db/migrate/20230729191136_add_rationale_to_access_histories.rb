class AddRationaleToAccessHistories < ActiveRecord::Migration[7.0]
  def change
    add_reference :access_histories, :account, foreign_key: true
    add_column :access_histories, :rationale, :string
    AccessHistory.find_each do |access_history|
      access_history.update(account_id: access_history.registration.account_id)
    end

    change_column_null :access_histories, :account_id, false
  end
end
