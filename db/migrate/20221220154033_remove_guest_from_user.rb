class RemoveGuestFromUser < ActiveRecord::Migration[6.1]
  def change
    remove_column :users, :guest, :boolean
    remove_column :global_configs, :guest_checkout, :boolean
  end
end
