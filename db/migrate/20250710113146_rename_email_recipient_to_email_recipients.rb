class RenameEmailRecipientToEmailRecipients < ActiveRecord::Migration[7.0]
  def change
    rename_column :global_configs, :email_recipient, :email_recipients
  end
end
