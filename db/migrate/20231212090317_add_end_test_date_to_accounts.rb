class AddEndTestDateToAccounts < ActiveRecord::Migration[7.0]
  def change
    add_column :accounts, :end_free_trial_date, :date
  end
end
