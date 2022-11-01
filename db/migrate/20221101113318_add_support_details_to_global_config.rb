class AddSupportDetailsToGlobalConfig < ActiveRecord::Migration[6.1]
  def change
    add_column :global_configs, :support_email, :string
    add_column :global_configs, :support_phone_number, :string
  end
end
