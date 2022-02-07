class AddGuestCheckoutToGlobalConfigs < ActiveRecord::Migration[6.1]
  def change
    add_column :global_configs, :guest_checkout, :boolean, default: false
  end
end
