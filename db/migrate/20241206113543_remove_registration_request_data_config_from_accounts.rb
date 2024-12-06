class RemoveRegistrationRequestDataConfigFromAccounts < ActiveRecord::Migration[7.0]
  def change
    remove_column :accounts, :registration_request_data_config, :jsonb
  end
end
