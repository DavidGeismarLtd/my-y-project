class AddRiseUpPartnerIdToGlobalConfig < ActiveRecord::Migration[7.0]
  def change
    add_column :global_configs, :rise_up_partner_id, :string
  end
end
