class AddRationaleToAccessHistories < ActiveRecord::Migration[7.0]
  def change
    add_reference :access_histories, :account, foreign_key: true

    add_column :access_histories, :rationale, :string
    add_references :access_histories, :forced_revokation_link, foreign_key: true
    AccessHistory.find_each do |access_history|
      access_history.account_id = access_history.registration.account_id
      access_history.save(validate: false)
    end
  end
end
