class AddGoogleTagManagerContainerIdToAccounts < ActiveRecord::Migration[6.1]
  def change
    add_column :accounts, :yunoo_google_tag_manager_container_id, :string
  end
end
