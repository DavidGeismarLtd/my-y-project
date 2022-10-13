class AddRecipientEmailAddressToGlobalConfig < ActiveRecord::Migration[6.1]
  def change
    add_column :global_configs, :email_recipient, :string
  end
end
